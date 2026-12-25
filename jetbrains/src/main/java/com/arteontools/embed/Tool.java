package com.arteontools.embed;

/**
 * One embeddable tool in one language.
 *
 * @param slug    names the tool in the embed address, for example "px-to-rem"
 * @param title   the tool name in the given language
 * @param pageUrl the full page of the tool, with instructions
 */
public record Tool(String slug, String title, String pageUrl) {
    @Override
    public String toString() {
        return title;
    }
}
