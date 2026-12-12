package handlers

// type BookService interface {
// 	GetBooks(ctx context.Context) ([]models.Book, error)
// }

// type BookHandler struct {
// 	service BookService
// }

// func NewBookHandler(service BookService) *BookHandler {
// 	return &BookHandler{service: service}
// }

// func (h *BookHandler) GetBooks(w http.ResponseWriter, r *http.Request) {
// 	books, err := h.service.GetBooks(r.Context())

// 	if err != nil {
// 		http.Error(w, "Failed to retrieve books",
// 			http.StatusInternalServerError)
// 		return
// 	}

// 	w.Header().Set("Content-Type", "application/json")
// 	json.NewEncoder(w).Encode(books)
// }
