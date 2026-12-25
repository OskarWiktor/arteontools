// Package hugo is a Hugo module with the "arteontool" shortcode, which puts
// free tools from ArteonTools (https://arteontools.com) in the content of a
// Hugo site: unit converters, a color contrast checker, a word counter and
// more than 300 others.
//
// The module holds layouts and data, not Go code. Add it to hugo.toml:
//
//	[[module.imports]]
//	path = "github.com/OskarWiktor/arteontools/hugo"
//
// To build widgets in your own Go program use
// github.com/OskarWiktor/arteontools/arteonembed.
package hugo
