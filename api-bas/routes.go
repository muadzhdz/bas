package main

import (
	"context"
	"encoding/json"
	"log"
	"net/http"
	"strings"
	"time"

	"api-bas/controllers"
	"api-bas/models"
)

func writeJSON(w http.ResponseWriter, status int, payload interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func withMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")

		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}

		defer func() {
			if rec := recover(); rec != nil {
				log.Printf("panic recovered: %v", rec)
				writeJSON(w, http.StatusInternalServerError, map[string]interface{}{
					"status":  false,
					"message": "Terjadi kesalahan internal server",
				})
			}
		}()

		next.ServeHTTP(w, r)
	})
}

func registerTableRoutes(mux *http.ServeMux, spec *controllers.TableSpec) {
	basePath := "/" + spec.Name
	itemPath := basePath + "/"

	mux.HandleFunc(basePath, func(w http.ResponseWriter, r *http.Request) {
		switch r.Method {
		case http.MethodGet:
			spec.HandleList(w, r)
		case http.MethodPost:
			spec.HandleCreate(w, r)
		default:
			w.Header().Set("Allow", "GET, POST")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
		}
	})

	mux.HandleFunc(itemPath, func(w http.ResponseWriter, r *http.Request) {
		id := strings.TrimPrefix(r.URL.Path, itemPath)
		if id == "" || strings.Contains(id, "/") {
			writeJSON(w, http.StatusBadRequest, map[string]interface{}{
				"status":  false,
				"message": "ID tidak valid",
			})
			return
		}

		switch r.Method {
		case http.MethodGet:
			spec.HandleGetByID(w, r)
		case http.MethodPut:
			spec.HandleUpdate(w, r)
		case http.MethodDelete:
			spec.HandleDelete(w, r)
		default:
			w.Header().Set("Allow", "GET, PUT, DELETE")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
		}
	})
}

func NewRouter() http.Handler {
	mux := http.NewServeMux()

	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet {
			w.Header().Set("Allow", "GET")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
			return
		}

		if models.DB != nil {
			ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
			defer cancel()
			if err := models.DB.PingContext(ctx); err != nil {
				writeJSON(w, http.StatusServiceUnavailable, map[string]interface{}{
					"status":  false,
					"message": "Database tidak tersedia",
				})
				return
			}
		}

		writeJSON(w, http.StatusOK, map[string]interface{}{
			"status":  true,
			"message": "ok",
		})
	})

	mux.HandleFunc("/openapi.json", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet {
			w.Header().Set("Allow", "GET")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
			return
		}
		controllers.OpenAPISpec(w, r)
	})

	mux.HandleFunc("/docs", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodGet {
			w.Header().Set("Allow", "GET")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
			return
		}
		controllers.SwaggerUI(w, r)
	})

	mux.HandleFunc("/auth/login", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.Header().Set("Allow", "POST")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
			return
		}
		controllers.AuthLogin(w, r)
	})

	// Dedicated typed controller for program_studi
	mux.HandleFunc("/program_studi", func(w http.ResponseWriter, r *http.Request) {
		switch r.Method {
		case http.MethodGet:
			controllers.GetProgramStudi(w, r)
		case http.MethodPost:
			controllers.CreateProgramStudi(w, r)
		default:
			w.Header().Set("Allow", "GET, POST")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
		}
	})

	mux.HandleFunc("/program_studi/", func(w http.ResponseWriter, r *http.Request) {
		id := strings.TrimPrefix(r.URL.Path, "/program_studi/")

		if id == "" || strings.Contains(id, "/") {
			writeJSON(w, http.StatusBadRequest, map[string]interface{}{
				"status":  false,
				"message": "ID tidak valid",
			})
			return
		}

		switch r.Method {
		case http.MethodGet:
			controllers.GetProgramStudiByID(w, r)
		case http.MethodPut:
			controllers.UpdateProgramStudi(w, r)
		case http.MethodDelete:
			controllers.DeleteProgramStudi(w, r)
		default:
			w.Header().Set("Allow", "GET, PUT, DELETE")
			writeJSON(w, http.StatusMethodNotAllowed, map[string]interface{}{
				"status":  false,
				"message": "Method tidak diizinkan",
			})
		}
	})

	// Schema-driven CRUD endpoints for the remaining 16 tables
	for _, spec := range controllers.AllTables {
		if spec.Name == "program_studi" {
			continue
		}
		registerTableRoutes(mux, spec)
	}

	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusNotFound, map[string]interface{}{
			"status":  false,
			"message": "Endpoint tidak ditemukan",
		})
	})

	return withMiddleware(mux)
}
