package repository

import (
	"github.com/jackc/pgx/v5/pgxpool"
)

type BookRepository struct {
	db *pgxpool.Pool
}

func NewBookRepository(db *pgxpool.Pool) *BookRepository {
	return &BookRepository{db: db}
}

// func (r *BookRepository) GetBooks(ctx context.Context) ([]models.Book, error) {
// 	rows, err := r.db.Query(ctx, `
// 		SELECT id, title, author, COALESCE(isbn, ''), book_type, is_read
// 		FROM books
// 		ORDER BY id`)
// 	if err != nil {
// 		return nil, err
// 	}
// 	defer rows.Close()

// 	books := []models.Book{} // an empty table returns [] instead of null
// 	for rows.Next() {
// 		var b models.Book
// 		if err := rows.Scan(&b.ID, &b.Title, &b.Author, &b.ISBN, &b.BookType, &b.IsRead); err != nil {
// 			return nil, err
// 		}
// 		books = append(books, b)
// 	}
// 	return books, rows.Err()
// }
