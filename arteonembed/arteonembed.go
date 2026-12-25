// Package arteonembed builds embed addresses and HTML for the free tools on
// ArteonTools (https://arteontools.com): unit converters, a px to rem
// calculator, a color contrast checker, a word and character counter and more
// than 300 others, in up to 18 languages.
//
// The package has no dependencies and makes no network requests. The list of
// tools is compiled in, so a typo in a tool name is an error in your program
// and not an empty frame on your page.
//
//	html, err := arteonembed.HTML("px-to-rem", arteonembed.Options{Lang: "de"})
//
// In html/template use [FuncMap]:
//
//	{{ arteontool "contrast-checker" "theme" "dark" }}
//
// The tool names are the last part of the addresses on the widgets page,
// https://arteontools.com/widgets.
package arteonembed

import (
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
	"html/template"
	"net/url"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"sync"
)

// Origin is the address the tools are loaded from.
const Origin = "https://arteontools.com"

// ScriptURL is the address of the optional script that fits the frame height
// to the tool. Without it the frame keeps [Options.Height] and scrolls inside.
const ScriptURL = Origin + "/embed.js"

// Limits of [Options.Height] in CSS pixels.
const (
	DefaultHeight = 640
	MinHeight     = 200
	MaxHeight     = 3000
)

// Errors returned for unknown input. Match them with errors.Is.
var (
	ErrUnknownTool   = errors.New("arteonembed: unknown tool")
	ErrUnknownLang   = errors.New("arteonembed: unknown language")
	ErrInvalidOption = errors.New("arteonembed: invalid option")
)

// Tool is one embeddable tool in one language.
type Tool struct {
	// Slug names the tool in the embed address, for example "px-to-rem".
	Slug string
	// Title is the tool name in the given language.
	Title string
	// PageURL is the full page of the tool, with instructions.
	PageURL string
}

// Options sets the look of a widget. The zero value is a light widget in
// English with rounded corners.
type Options struct {
	// Lang is a two-letter language code. Empty means "en".
	Lang string
	// Theme is "light" (default), "dark" or "auto", which follows the
	// visitor's system.
	Theme string
	// Color is "default", "blue", "violet", "red", "orange", "pink",
	// "graphite" or a hex color such as "#1d4ed8".
	Color string
	// Corners is "rounded" (default) or "square".
	Corners string
	// Text is "normal" (default) or "large".
	Text string
	// Border adds a thin line around the widget.
	Border bool
	// Height is the starting height in pixels, from MinHeight to MaxHeight.
	// Zero means DefaultHeight.
	Height int
	// Credit adds a line under the widget with a link to the tool page.
	Credit bool
}

//go:embed catalog.json
var catalogJSON []byte

type locale struct {
	credit string
	tools  []Tool
	bySlug map[string]Tool
}

var loadCatalog = sync.OnceValue(func() map[string]locale {
	var raw struct {
		Locales map[string]struct {
			Credit string      `json:"credit"`
			Tools  [][3]string `json:"tools"`
		} `json:"locales"`
	}
	if err := json.Unmarshal(catalogJSON, &raw); err != nil {
		panic("arteonembed: broken catalog.json: " + err.Error())
	}
	out := make(map[string]locale, len(raw.Locales))
	for lang, l := range raw.Locales {
		loc := locale{credit: l.Credit, bySlug: make(map[string]Tool, len(l.Tools))}
		for _, t := range l.Tools {
			tool := Tool{Slug: t[0], Title: t[1], PageURL: Origin + t[2]}
			loc.tools = append(loc.tools, tool)
			loc.bySlug[tool.Slug] = tool
		}
		out[lang] = loc
	}
	return out
})

// Langs returns the language codes that have tools, in alphabetical order.
func Langs() []string {
	catalog := loadCatalog()
	langs := make([]string, 0, len(catalog))
	for lang := range catalog {
		langs = append(langs, lang)
	}
	sort.Strings(langs)
	return langs
}

// Tools returns the tools available in a language. The slice is a copy. An
// unknown language gives an empty slice.
func Tools(lang string) []Tool {
	return append([]Tool(nil), loadCatalog()[cleanWord(lang)].tools...)
}

// Lookup finds a tool in a language.
func Lookup(lang, slug string) (Tool, bool) {
	tool, ok := loadCatalog()[cleanWord(lang)].bySlug[cleanWord(slug)]
	return tool, ok
}

// URL returns the address of a widget for the src of your own iframe.
func URL(slug string, o Options) (string, error) {
	w, err := resolve(slug, o)
	if err != nil {
		return "", err
	}
	return w.src, nil
}

// HTML returns the widget: an iframe and, with [Options.Credit], a line with a
// link to the tool page. Everything in it is escaped.
func HTML(slug string, o Options) (template.HTML, error) {
	w, err := resolve(slug, o)
	if err != nil {
		return "", err
	}
	esc := template.HTMLEscapeString

	width, border := "100%", "border:0"
	if o.Border {
		radius := 12
		if w.square {
			radius = 0
		}
		width = "calc(100% - 2px)"
		border = fmt.Sprintf("border:1px solid #c9ccc2;border-radius:%dpx", radius)
	}
	dir := "ltr"
	if w.lang == "ar" {
		dir = "rtl"
	}

	var b strings.Builder
	fmt.Fprintf(&b, `<div class="arteon-tools-widget" lang="%s" dir="%s">`, esc(w.lang), dir)
	fmt.Fprintf(&b, `<iframe src="%s" title="%s" data-arteon-embed loading="lazy" allow="clipboard-write" style="display:block;width:%s;height:%dpx;%s"></iframe>`,
		esc(w.src), esc(w.tool.Title), width, w.height, border)
	if o.Credit {
		before, after, _ := strings.Cut(w.credit, "{brand}")
		fmt.Fprintf(&b, `<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">%s<a href="%s">ArteonTools</a>%s</p>`,
			esc(before), esc(w.tool.PageURL), esc(after))
	}
	b.WriteString(`</div>`)
	return template.HTML(b.String()), nil
}

// Script returns the script tag that fits the height of every widget on the
// page. Add it once per page.
func Script() template.HTML {
	return template.HTML(`<script src="` + ScriptURL + `" defer></script>`)
}

// FuncMap returns the functions "arteontool" and "arteontoolScript" for
// html/template. "arteontool" takes the tool name and pairs of option names
// and values: lang, theme, color, corners, text, border, height, credit.
//
//	{{ arteontool "px-to-rem" "lang" "fr" "height" 500 "credit" true }}
//	{{ arteontoolScript }}
func FuncMap() template.FuncMap {
	return template.FuncMap{
		"arteontool":       fromPairs,
		"arteontoolScript": Script,
	}
}

func fromPairs(slug string, pairs ...any) (template.HTML, error) {
	if len(pairs)%2 != 0 {
		return "", fmt.Errorf("%w: options must come in name and value pairs", ErrInvalidOption)
	}
	var o Options
	for i := 0; i < len(pairs); i += 2 {
		name, value := fmt.Sprint(pairs[i]), fmt.Sprint(pairs[i+1])
		var err error
		switch name {
		case "lang":
			o.Lang = value
		case "theme":
			o.Theme = value
		case "color":
			o.Color = value
		case "corners":
			o.Corners = value
		case "text":
			o.Text = value
		case "border":
			o.Border, err = strconv.ParseBool(value)
		case "credit":
			o.Credit, err = strconv.ParseBool(value)
		case "height":
			if o.Height, err = strconv.Atoi(value); err == nil && o.Height == 0 {
				err = strconv.ErrRange
			}
		default:
			return "", fmt.Errorf("%w: unknown name %q", ErrInvalidOption, name)
		}
		if err != nil {
			return "", fmt.Errorf("%w: %s=%q", ErrInvalidOption, name, value)
		}
	}
	return HTML(slug, o)
}

type widget struct {
	lang, src, credit string
	tool              Tool
	height            int
	square            bool
}

var hexColor = regexp.MustCompile(`^#?([0-9a-f]{6})$`)

func resolve(slug string, o Options) (widget, error) {
	lang := cleanWord(o.Lang)
	if lang == "" {
		lang = "en"
	}
	loc, ok := loadCatalog()[lang]
	if !ok {
		return widget{}, fmt.Errorf("%w: %q", ErrUnknownLang, o.Lang)
	}
	tool, ok := loc.bySlug[cleanWord(slug)]
	if !ok {
		return widget{}, fmt.Errorf("%w: %q in language %q", ErrUnknownTool, slug, lang)
	}

	height := o.Height
	if height == 0 {
		height = DefaultHeight
	}
	if height < MinHeight || height > MaxHeight {
		return widget{}, fmt.Errorf("%w: height %d is outside %d to %d", ErrInvalidOption, height, MinHeight, MaxHeight)
	}

	query := url.Values{}
	add := func(name, value string, allowed ...string) error {
		value = cleanWord(value)
		if value == "" || value == allowed[0] {
			return nil
		}
		for _, a := range allowed {
			if value == a {
				query.Set(name, value)
				return nil
			}
		}
		return fmt.Errorf("%w: %s %q, use one of %s", ErrInvalidOption, name, value, strings.Join(allowed, ", "))
	}
	if m := hexColor.FindStringSubmatch(cleanWord(o.Color)); m != nil {
		query.Set("color", m[1])
	} else if err := add("color", o.Color, "default", "blue", "violet", "red", "orange", "pink", "graphite"); err != nil {
		return widget{}, err
	}
	if err := add("theme", o.Theme, "light", "dark", "auto"); err != nil {
		return widget{}, err
	}
	if err := add("corners", o.Corners, "rounded", "square"); err != nil {
		return widget{}, err
	}
	if err := add("text", o.Text, "normal", "large"); err != nil {
		return widget{}, err
	}

	src := Origin + "/embed/" + lang + "/" + tool.Slug
	if len(query) > 0 {
		src += "?" + query.Encode()
	}
	return widget{
		lang:   lang,
		src:    src,
		credit: loc.credit,
		tool:   tool,
		height: height,
		square: query.Get("corners") == "square",
	}, nil
}

func cleanWord(s string) string { return strings.ToLower(strings.TrimSpace(s)) }
