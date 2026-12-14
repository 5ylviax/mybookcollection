package repository

import (
	"context"

	"github.com/5ylviax/moldedbooks/internal/models"
	"github.com/jackc/pgx/v5/pgxpool"
)

type BookRepository struct {
	db *pgxpool.Pool
}

func NewBookRepository(db *pgxpool.Pool) *BookRepository {
	return &BookRepository{db: db}
}

func (r *BookRepository) Insert(ctx context.Context, b models.Book) (models.Book, error) {
	err := r.db.QueryRow(ctx,
		`INSERT INTO books (title, author, isbn, book_type, is_read)
		 VALUES ($1,$2,$3,$4,$5) RETURNING id`,
		b.Title, b.Author, b.ISBN, b.BookType, b.IsRead).Scan(&b.ID)
	return b, err
}
