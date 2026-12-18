package main

import (
	"context"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"api-bas/models"
)

func main() {
	models.ConnectDB()
	defer func() {
		if models.DB != nil {
			_ = models.DB.Close()
		}
	}()

	port := os.Getenv("APP_PORT")
	if port == "" {
		port = "8085"
	}
	addr := ":" + port

	srv := &http.Server{
		Addr:              addr,
		Handler:           NewRouter(),
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		log.Printf("API-BAS server running at http://localhost%s", addr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("Server gagal berjalan: %v", err)
		}
	}()

	<-ctx.Done()
	log.Println("Mematikan server API-BAS...")

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := srv.Shutdown(shutdownCtx); err != nil {
		log.Printf("Gagal shutdown server dengan bersih: %v", err)
	}
}
