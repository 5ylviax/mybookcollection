package services

import (
	"context"
	"errors"
	"strings"

	"github.com/5ylviax/moldedbooks/internal/models"
	"github.com/5ylviax/moldedbooks/internal/repository"
)

type BookService struct {
	books *repository.BookRepository
}

func NewBookService(r *repository.BookRepository) *BookService {
	return &BookService{books: r}
}

func (s *BookService) AddBook(ctx context.Context, b models.Book) (models.Book, error) {
	if strings.TrimSpace(b.Title) == "" || strings.TrimSpace(b.Author) == "" {
		return models.Book{}, errors.New("title and author are required")
	}
	return s.books.Insert(ctx, b)
}
