package com.arteontools.embed;

import com.google.gson.Gson;
import org.junit.Test;

import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertThrows;
import static org.junit.Assert.assertTrue;

/** Compares the output with test vectors written by the Go package. */
public class EmbedCodeTest {
    @Test
    public void matchesEveryVector() {
        Vector[] vectors = new Gson().fromJson(new InputStreamReader(
                getClass().getResourceAsStream("/vectors.json"), StandardCharsets.UTF_8), Vector[].class);
        assertEquals(123, vectors.length);
        for (Vector v : vectors) {
            WidgetOptions options = new WidgetOptions(
                    v.Lang, v.Theme, v.Color, v.Corners, v.Text, v.Border, v.Height, v.Credit);
            if (v.Fails) {
                assertThrows(IllegalArgumentException.class, () -> EmbedCode.html(v.Slug, options));
            } else {
                assertEquals(v.HTML, EmbedCode.html(v.Slug, options));
                assertEquals(v.URL, EmbedCode.url(v.Slug, options));
            }
        }
    }

    @Test
    public void listsToolsInEveryLanguage() {
        assertEquals(18, Catalog.languages().size());
        assertTrue(Catalog.tools("en").size() > 300);
        assertTrue(Catalog.tools("xx").isEmpty());
        assertTrue(Catalog.tools(null).isEmpty());
        for (String lang : Catalog.languages()) {
            for (Tool tool : Catalog.tools(lang)) {
                assertTrue(EmbedCode.html(tool.slug(), WidgetOptions.defaults(lang)).contains("/embed/" + lang + "/"));
            }
        }
    }

    private static final class Vector {
        String Slug, Lang, Theme, Color, Corners, Text, URL, HTML;
        boolean Border, Credit, Fails;
        int Height;
    }
}
