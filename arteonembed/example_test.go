package arteonembed_test

import (
	"fmt"

	"github.com/OskarWiktor/arteontools/arteonembed"
)

func ExampleURL() {
	src, err := arteonembed.URL("px-to-rem", arteonembed.Options{Lang: "de", Theme: "auto"})
	fmt.Println(src, err)
	// Output: https://arteontools.com/embed/de/px-to-rem?theme=auto <nil>
}

func ExampleLookup() {
	tool, ok := arteonembed.Lookup("en", "px-to-rem")
	fmt.Println(tool.Slug, ok)
	// Output: px-to-rem true
}
