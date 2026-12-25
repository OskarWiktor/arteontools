package arteonembed

import (
	"errors"
	"html/template"
	"strings"
	"testing"
)

func TestCatalog(t *testing.T) {
	if n := len(Langs()); n != 18 {
		t.Fatalf("languages: %d, want 18", n)
	}
	for _, lang := range Langs() {
		tools := Tools(lang)
		if len(tools) == 0 {
			t.Errorf("%s: no tools", lang)
		}
		for _, tool := range tools {
			if tool.Slug == "" || tool.Title == "" || !strings.HasPrefix(tool.PageURL, Origin+"/") {
				t.Errorf("%s: incomplete tool %+v", lang, tool)
			}
			if _, err := HTML(tool.Slug, Options{Lang: lang, Credit: true}); err != nil {
				t.Errorf("%s/%s: %v", lang, tool.Slug, err)
			}
		}
	}
	if len(Tools("xx")) != 0 {
		t.Error("unknown language has tools")
	}
}

func TestToolsReturnsCopy(t *testing.T) {
	Tools("en")[0].Slug = "changed"
	if Tools("en")[0].Slug == "changed" {
		t.Error("caller can change the catalog")
	}
}

func TestURL(t *testing.T) {
	cases := []struct {
		slug string
		o    Options
		want string
	}{
		{"px-to-rem", Options{}, "https://arteontools.com/embed/en/px-to-rem"},
		{" PX-to-REM ", Options{Lang: "DE", Theme: "Light", Color: "default"}, "https://arteontools.com/embed/de/px-to-rem"},
		{"px-to-rem", Options{Theme: "auto", Color: "#1D4ED8", Corners: "square", Text: "large"},
			"https://arteontools.com/embed/en/px-to-rem?color=1d4ed8&corners=square&text=large&theme=auto"},
	}
	for _, c := range cases {
		got, err := URL(c.slug, c.o)
		if err != nil || got != c.want {
			t.Errorf("URL(%q, %+v) = %q, %v; want %q", c.slug, c.o, got, err, c.want)
		}
	}
}

func TestErrors(t *testing.T) {
	cases := []struct {
		slug string
		o    Options
		want error
	}{
		{"", Options{}, ErrUnknownTool},
		{"../px-to-rem", Options{}, ErrUnknownTool},
		{"px-to-rem", Options{Lang: "xx"}, ErrUnknownLang},
		{"word-counter", Options{Lang: "hi"}, ErrUnknownTool},
		{"px-to-rem", Options{Theme: "neon"}, ErrInvalidOption},
		{"px-to-rem", Options{Color: `#12345"`}, ErrInvalidOption},
		{"px-to-rem", Options{Corners: "round"}, ErrInvalidOption},
		{"px-to-rem", Options{Text: "huge"}, ErrInvalidOption},
		{"px-to-rem", Options{Height: -1}, ErrInvalidOption},
		{"px-to-rem", Options{Height: 99999}, ErrInvalidOption},
	}
	for _, c := range cases {
		if _, err := HTML(c.slug, c.o); !errors.Is(err, c.want) {
			t.Errorf("HTML(%q, %+v) error = %v, want %v", c.slug, c.o, err, c.want)
		}
	}
}

func TestHTML(t *testing.T) {
	html, err := HTML("px-to-rem", Options{Lang: "ar", Border: true, Corners: "square", Theme: "dark", Text: "large", Credit: true})
	if err != nil {
		t.Fatal(err)
	}
	for _, want := range []string{`lang="ar" dir="rtl"`, `border-radius:0px`, `height:640px`, `corners=square&amp;text=large&amp;theme=dark`, `>ArteonTools</a>`} {
		if !strings.Contains(string(html), want) {
			t.Errorf("missing %q in %s", want, html)
		}
	}
	plain, _ := HTML("px-to-rem", Options{})
	if strings.Contains(string(plain), "<a ") {
		t.Error("credit link without Credit")
	}
}

func TestTemplate(t *testing.T) {
	run := func(src string) (string, error) {
		var b strings.Builder
		err := template.Must(template.New("t").Funcs(FuncMap()).Parse(src)).Execute(&b, nil)
		return b.String(), err
	}
	out, err := run(`{{ arteontool "contrast-checker" "theme" "dark" "height" 500 "credit" true "border" "true" }}{{ arteontoolScript }}`)
	if err != nil {
		t.Fatal(err)
	}
	for _, want := range []string{"<iframe src=\"https://arteontools.com/embed/en/contrast-checker?theme=dark\"", "height:500px", "embed.js"} {
		if !strings.Contains(out, want) {
			t.Errorf("missing %q in %s", want, out)
		}
	}
	for _, bad := range []string{
		`{{ arteontool "px-to-rem" "theme" }}`,
		`{{ arteontool "px-to-rem" "size" "1" }}`,
		`{{ arteontool "px-to-rem" "height" "tall" }}`,
		`{{ arteontool "px-to-rem" "height" 0 }}`,
		`{{ arteontool "px-to-rem" "credit" "maybe" }}`,
		`{{ arteontool "nope" }}`,
	} {
		if _, err := run(bad); err == nil {
			t.Errorf("no error for %s", bad)
		}
	}
}
