package sources

import "net/http"

type OpenLibraryClient struct {
	client *http.Client
}
type OpenLibraryResponse struct {
	NumFound      int   `json:"numFound"`
	NumFoundExact bool  `json:"numFoundExact"`
	Start         int   `json:"start"`
	Docs          []Doc `json:"docs"`
}

type Doc struct {
	Key                 string           `json:"key"`
	AuthorName          []string         `json:"author_name"`
	AuthorKey           []string         `json:"author_key"`
	CoverI              int              `json:"cover_i"`
	EditionCount        int              `json:"edition_count"`
	Title               string           `json:"title"`
	FirstPublishYear    int              `json:"first_publish_year"`
	Language            []string         `json:"language"`
	Format              []string         `json:"format"`
	PublishDate         []string         `json:"publish_date"`
	ISBN                []string         `json:"isbn"`
	Subject             []string         `json:"subject"`
	NumberOfPagesMedian int              `json:"number_of_pages_median"`
	Editions            EditionsResponse `json:"editions"`
}

type EditionsResponse struct {
	NumFound      int       `json:"numFound"`
	Start         int       `json:"start"`
	NumFoundExact bool      `json:"numFoundExact"`
	Docs          []Edition `json:"docs"`
}

type Edition struct {
	Key         string   `json:"key"`
	Title       string   `json:"title"`
	Language    []string `json:"language"`
	EbookAccess string   `json:"ebook_access"`
}

// Work
type Work struct {
	Title       string       `json:"title"`
	Key         string       `json:"key"`
	Authors     []WorkAuthor `json:"authors"`
	Description string       `json:"description"`
	Covers      []int        `json:"covers"`
	Subjects    []string     `json:"subjects"`
}

type Reference struct {
	Key string `json:"key"`
}

type WorkAuthor struct {
	Author Reference `json:"author"`
}

const base_url = "https://openlibrary.org"

type BookSource interface {
	Search(query string) (OpenLibraryResponse, error)
	GetWork(workID string) (Work, error)
	GetByISBN(isbn string) (Edition, error)
}

func main() {

}
