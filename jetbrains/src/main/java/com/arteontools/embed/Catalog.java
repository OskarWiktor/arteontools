package com.arteontools.embed;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/** The list of tools in every language, read once from the packaged file. */
public final class Catalog {
    static final String ORIGIN = "https://arteontools.com";

    private static final Map<String, Language> LANGUAGES = load();

    private Catalog() {
    }

    /** Returns the language codes that have tools, in alphabetical order. */
    public static List<String> languages() {
        return List.copyOf(LANGUAGES.keySet());
    }

    /** Returns the tools available in a language. An unknown language gives an empty list. */
    public static List<Tool> tools(String lang) {
        Language language = LANGUAGES.get(EmbedCode.cleanWord(lang));
        return language == null ? List.of() : List.copyOf(language.tools.values());
    }

    static Language language(String lang) {
        return LANGUAGES.get(lang);
    }

    private static Map<String, Language> load() {
        Map<String, Language> languages = new TreeMap<>();
        Language current = null;
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(
                Catalog.class.getResourceAsStream("catalog.tsv"), StandardCharsets.UTF_8))) {
            for (String line; (line = reader.readLine()) != null; ) {
                String[] cells = line.split("\t", -1);
                if (cells[0].equals("L")) {
                    current = new Language(cells[2], new LinkedHashMap<>());
                    languages.put(cells[1], current);
                } else {
                    current.tools.put(cells[1], new Tool(cells[1], cells[2], ORIGIN + cells[3]));
                }
            }
        } catch (IOException error) {
            throw new UncheckedIOException(error);
        }
        return Collections.unmodifiableMap(languages);
    }

    record Language(String credit, Map<String, Tool> tools) {
    }
}
