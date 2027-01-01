// Palette Check is a small web server for one color palette stored in one file.
package main

import (
	"embed"
	"encoding/json"
	"errors"
	"io/fs"
	"log"
	"net/http"
	"os"
	"regexp"
	"strings"
	"sync"
	"unicode/utf8"
)

const (
	maxColors    = 16
	maxNameRunes = 40
	maxBodyBytes = 16 << 10
)

//go:embed web
var webFiles embed.FS

var hexPattern = regexp.MustCompile(`^#[0-9A-F]{6}$`)

type color struct {
	Name string `json:"name"`
	Hex  string `json:"hex"`
}

type palette struct {
	Revision int     `json:"revision"`
	Colors   []color `json:"colors"`
}

type store struct {
	mutex sync.Mutex
	path  string
}

func (s *store) read() (palette, error) {
	current := palette{Colors: []color{}}
	data, err := os.ReadFile(s.path)
	if errors.Is(err, fs.ErrNotExist) {
		return current, nil
	}
	if err != nil {
		return current, err
	}
	return current, json.Unmarshal(data, &current)
}

var errConflict = errors.New("the palette changed in the meantime")

// replace writes to a second file first, so a crash never leaves half a palette.
func (s *store) replace(next palette) (palette, error) {
	s.mutex.Lock()
	defer s.mutex.Unlock()
	current, err := s.read()
	if err != nil {
		return current, err
	}
	if current.Revision != next.Revision {
		return current, errConflict
	}
	next.Revision++
	data, err := json.Marshal(next)
	if err != nil {
		return current, err
	}
	if err := os.WriteFile(s.path+".new", data, 0o600); err != nil {
		return current, err
	}
	return next, os.Rename(s.path+".new", s.path)
}

func validate(colors []color) error {
	if len(colors) > maxColors {
		return errors.New("too many colors")
	}
	seen := map[string]bool{}
	for _, item := range colors {
		if !hexPattern.MatchString(item.Hex) || seen[item.Hex] {
			return errors.New("wrong or repeated hex code")
		}
		if utf8.RuneCountInString(item.Name) > maxNameRunes {
			return errors.New("a name is too long")
		}
		seen[item.Hex] = true
	}
	return nil
}

// Sandstorm sets this header for every request and removes any copy sent by the browser.
func canEdit(request *http.Request) bool {
	for _, permission := range strings.Split(request.Header.Get("X-Sandstorm-Permissions"), ",") {
		if permission == "edit" {
			return true
		}
	}
	return false
}

func sendJSON(writer http.ResponseWriter, value any) {
	writer.Header().Set("Content-Type", "application/json")
	writer.Header().Set("Cache-Control", "no-store")
	if err := json.NewEncoder(writer).Encode(value); err != nil {
		log.Print(err)
	}
}

func newHandler(s *store) http.Handler {
	static, err := fs.Sub(webFiles, "web")
	if err != nil {
		log.Fatal(err)
	}
	mux := http.NewServeMux()
	mux.Handle("GET /", http.FileServerFS(static))
	mux.HandleFunc("GET /api/palette", func(writer http.ResponseWriter, request *http.Request) {
		s.mutex.Lock()
		current, err := s.read()
		s.mutex.Unlock()
		if err != nil {
			log.Print(err)
			http.Error(writer, "the palette cannot be read", http.StatusInternalServerError)
			return
		}
		sendJSON(writer, struct {
			palette
			CanEdit bool `json:"canEdit"`
		}{current, canEdit(request)})
	})
	mux.HandleFunc("PUT /api/palette", func(writer http.ResponseWriter, request *http.Request) {
		if !canEdit(request) {
			http.Error(writer, "you can only view this palette", http.StatusForbidden)
			return
		}
		next := palette{Colors: []color{}}
		body := http.MaxBytesReader(writer, request.Body, maxBodyBytes)
		if err := json.NewDecoder(body).Decode(&next); err != nil {
			http.Error(writer, "wrong data", http.StatusBadRequest)
			return
		}
		if next.Colors == nil {
			next.Colors = []color{}
		}
		if err := validate(next.Colors); err != nil {
			http.Error(writer, err.Error(), http.StatusBadRequest)
			return
		}
		saved, err := s.replace(next)
		if errors.Is(err, errConflict) {
			http.Error(writer, err.Error(), http.StatusConflict)
			return
		}
		if err != nil {
			log.Print(err)
			http.Error(writer, "the palette cannot be saved", http.StatusInternalServerError)
			return
		}
		sendJSON(writer, map[string]int{"revision": saved.Revision})
	})
	return mux
}

func main() {
	path := "/var/palette.json"
	if custom := os.Getenv("PALETTE_FILE"); custom != "" {
		path = custom
	}
	log.Fatal(http.ListenAndServe("127.0.0.1:8000", newHandler(&store{path: path})))
}
