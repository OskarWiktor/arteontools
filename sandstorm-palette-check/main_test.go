package main

import (
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"strings"
	"testing"
)

func send(handler http.Handler, method, body, permissions string) *httptest.ResponseRecorder {
	request := httptest.NewRequest(method, "/api/palette", strings.NewReader(body))
	request.Header.Set("X-Sandstorm-Permissions", permissions)
	recorder := httptest.NewRecorder()
	handler.ServeHTTP(recorder, request)
	return recorder
}

func TestPalette(t *testing.T) {
	handler := newHandler(&store{path: filepath.Join(t.TempDir(), "palette.json")})
	blue := `{"revision":0,"colors":[{"name":"Blue","hex":"#1D4ED8"}]}`
	steps := []struct {
		name, method, body, permissions string
		status                          int
		contains                        string
	}{
		{"empty palette", "GET", "", "", 200, `"colors":[],"canEdit":false`},
		{"viewer cannot save", "PUT", blue, "", 403, ""},
		{"editor saves", "PUT", blue, "edit", 200, `"revision":1`},
		{"old revision", "PUT", blue, "edit", 409, ""},
		{"wrong hex", "PUT", `{"revision":1,"colors":[{"hex":"red"}]}`, "edit", 400, ""},
		{"repeated hex", "PUT", `{"revision":1,"colors":[{"hex":"#000000"},{"hex":"#000000"}]}`, "edit", 400, ""},
		{"long name", "PUT", `{"revision":1,"colors":[{"hex":"#000000","name":"` + strings.Repeat("ż", 41) + `"}]}`, "edit", 400, ""},
		{"too many", "PUT", `{"revision":1,"colors":[` + strings.Repeat(`{"hex":"#000000"},`, 16) + `{"hex":"#000001"}]}`, "edit", 400, ""},
		{"not JSON", "PUT", "hello", "edit", 400, ""},
		{"too big", "PUT", `{"revision":1,"x":"` + strings.Repeat("a", 20000) + `"}`, "edit", 400, ""},
		{"still saved", "GET", "", "edit", 200, `"name":"Blue","hex":"#1D4ED8"}],"canEdit":true`},
		{"null colors", "PUT", `{"revision":1,"colors":null}`, "edit", 200, `"revision":2`},
		{"empty again", "GET", "", "edit", 200, `"colors":[]`},
	}
	for _, step := range steps {
		answer := send(handler, step.method, step.body, step.permissions)
		if answer.Code != step.status || !strings.Contains(answer.Body.String(), step.contains) {
			t.Errorf("%s: got %d %s", step.name, answer.Code, answer.Body)
		}
	}
}
