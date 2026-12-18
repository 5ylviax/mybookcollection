package models

type Book struct {
	ID       int    `json:"id"`
	Title    string `json:"title"`
	Author   string `json:"author"`
	ISBN     string `json:"isbn"`
	BookType string `json:"bookType"`
	IsRead   bool   `json:"isRead"`
}

type OpenLibraryResponse struct {
	NumFound int       `json:"numFound"`
	Docs     []BookDoc `json:"docs"`
}
