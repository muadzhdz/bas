package main

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHealthEndpoint(t *testing.T) {
	router := NewRouter()

	req := httptest.NewRequest(http.MethodGet, "/health", nil)
	rec := httptest.NewRecorder()
	router.ServeHTTP(rec, req)

	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200, got %d", rec.Code)
	}
	if got := rec.Header().Get("Access-Control-Allow-Origin"); got != "*" {
		t.Fatalf("expected CORS header '*', got %q", got)
	}

	var resp map[string]interface{}
	if err := json.NewDecoder(rec.Body).Decode(&resp); err != nil {
		t.Fatalf("expected JSON body: %v", err)
	}
	if resp["status"] != true {
		t.Fatalf("expected status=true, got %v", resp["status"])
	}
}

func TestRouterErrorsAreJSON(t *testing.T) {
	router := NewRouter()

	tests := []struct {
		method string
		path   string
		want   int
	}{
		{http.MethodPatch, "/program_studi", http.StatusMethodNotAllowed},
		{http.MethodPatch, "/program_studi/1", http.StatusMethodNotAllowed},
		{http.MethodGet, "/program_studi/", http.StatusBadRequest},
		{http.MethodGet, "/unknown", http.StatusNotFound},
		{http.MethodOptions, "/program_studi", http.StatusNoContent},
	}

	for _, tc := range tests {
		req := httptest.NewRequest(tc.method, tc.path, nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)

		if rec.Code != tc.want {
			t.Errorf("%s %s: expected %d, got %d", tc.method, tc.path, tc.want, rec.Code)
		}
		if tc.want != http.StatusNoContent {
			if ct := rec.Header().Get("Content-Type"); ct != "application/json" {
				t.Errorf("%s %s: expected application/json, got %q", tc.method, tc.path, ct)
			}
		}
	}
}

func TestOpenAPIAndSwaggerDocs(t *testing.T) {
	router := NewRouter()

	req := httptest.NewRequest(http.MethodGet, "/openapi.json", nil)
	rec := httptest.NewRecorder()
	router.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("expected 200 for /openapi.json, got %d", rec.Code)
	}
	var spec map[string]interface{}
	if err := json.NewDecoder(rec.Body).Decode(&spec); err != nil {
		t.Fatalf("invalid OpenAPI JSON: %v", err)
	}
	paths, ok := spec["paths"].(map[string]interface{})
	if !ok || len(paths) < 36 {
		t.Fatalf("expected at least 36 paths (17 tables * 2 + health + login), got %d", len(paths))
	}

	reqDocs := httptest.NewRequest(http.MethodGet, "/docs", nil)
	recDocs := httptest.NewRecorder()
	router.ServeHTTP(recDocs, reqDocs)
	if recDocs.Code != http.StatusOK {
		t.Fatalf("expected 200 for /docs, got %d", recDocs.Code)
	}
}
