package sources

type OpenLibraryResponse struct {
	NumFound int   `json:"numFound"`
	Docs     []Doc `json:"docs"`
	Start    int   `json:"start"`
}

type Doc struct {
	Key                 string   `json:"key"`
	AuthorName          []string `json:"author_name"`
	AuthorKey           []string `json:"author_key"`
	CoverI              int      `json:"cover_i"`
	HasFullText         bool     `json:"has_fulltext"`
	EditionCount        int      `json:"edition_count"`
	Title               string   `json:"title"`
	FirstPublishYear    int      `json:"first_publish_year"`
	IA                  []string `json:"ia"`
	Language            []string `json:"language"`
	Format              []string `json:"format"`
	PublishDate         []string `json:"publish_date"`
	ISBN                []string `json:"isbn"`
	Subject             []string `json:"subject"`
	NumberOfPagesMedian int      `json:"number_of_pages_median"`
}

type OpenLibaryy interface {
	Search(data string) error
}

func main() {

}
