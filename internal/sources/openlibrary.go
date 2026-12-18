package sources

type OpenLibraryResponse struct {
	NumFound int       `json:"numFound"`
	Docs     []BookDoc `json:"docs"`
	Start    int       `json:"start"`
}

type BookDoc struct {
}

type OpenLibaryy interface {
	Search(data string) error
}

func Search() {

}
