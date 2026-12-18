package main

import (
	"context"
	"errors"
	"log"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/5ylviax/moldedbooks/internal/database"
	"github.com/5ylviax/moldedbooks/internal/repository"
	"github.com/5ylviax/moldedbooks/internal/services"
)

type App struct {
	Log   *log.Logger
	Books *services.BookService
}

func main() {

	// Establish a database connection pool
	ctx := context.Background()

	dsn := os.Getenv("DATABASE_URL")
	if dsn == "" {
		log.Fatal("DATABASE_URL is not set: start the app with `make run`, which loads .env")
	}

	db, err := database.New(ctx, dsn)
	if err != nil {
		slog.Error("database connection failed", "err", err)
		os.Exit(1)
	}
	defer db.Close()

	slog.Info("database initialized successfully")

	if err := database.Migrate(ctx, db); err != nil {
		slog.Error("migration failed", "err", err)
		os.Exit(1)
	}

	slog.Info("migration applied")

	repo := repository.NewBookRepository(db)
	bookService := services.NewBookService(repo)
	slog.Info("services initialized")

	app := &App{
		Log:   log.Default(),
		Books: bookService,
	}

	mux := http.NewServeMux()

	// Incoming Request
	mux.HandleFunc("POST /api/v1/books", app.addBook)
	// Outgoing Request

	slog.Info("handlers initialized")

	srv := &http.Server{
		Addr:              ":8080",
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	sigCtx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		slog.Info("starting server goroutine...", "url", srv.Addr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			slog.Error("server stopped", "err", err)
			os.Exit(1)
		}
	}()

	<-sigCtx.Done()

	slog.Info("shutting down")
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		slog.Error("shutdown failed", "err", err)
	}
}
