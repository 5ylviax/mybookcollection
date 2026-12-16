package main

import (
	"encoding/json"
	"log"
	"net/http"

	"github.com/5ylviax/moldedbooks/internal/models"
)

func (app *App) addBook(w http.ResponseWriter, r *http.Request) {
	var b models.Book
	if err := json.NewDecoder(r.Body).Decode(&b); err != nil {
		http.Error(w, "invalid JSON", http.StatusBadRequest)
		return
	}
	created, err := app.Books.AddBook(r.Context(), b)
	if err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)
	if err := json.NewEncoder(w).Encode(created); err != nil {
		log.Printf("encode response: %v", err)
	}
	
	/* Test
	curl.exe -X POST http://localhost:8080/api/v1/books -H "Content-Type: application/json" -d "{\"title\":\"The Hobbit\",\"author\":\"J.R.R. Tolkien\"}"
	*/
}
