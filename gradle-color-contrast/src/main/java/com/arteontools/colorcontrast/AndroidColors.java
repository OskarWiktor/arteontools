package com.arteontools.colorcontrast;

import java.io.File;
import java.io.IOException;
import java.util.Arrays;
import java.util.Collection;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import org.gradle.api.GradleException;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.SAXException;

/** The color resources of one or more Android res folders. A later folder overrides an earlier one. */
final class AndroidColors {
    private static final Pattern REFERENCE = Pattern.compile("@color/([\\w.]+)");
    private static final Map<String, String> SYSTEM_COLORS =
            Map.of("@android:color/white", "#FFFFFF", "@android:color/black", "#000000");

    private final Map<String, String> light = new LinkedHashMap<>();
    private final Map<String, String> dark = new LinkedHashMap<>();
    private final Set<String> changedAtNight;

    AndroidColors(Collection<File> resFolders) {
        Map<String, String> night = new LinkedHashMap<>();
        for (File folder : resFolders) {
            light.putAll(readValues(new File(folder, "values")));
            night.putAll(readValues(new File(folder, "values-night")));
        }
        dark.putAll(light);
        dark.putAll(night);
        changedAtNight = night.keySet();
    }

    boolean contains(String name) {
        return dark.containsKey(name);
    }

    Optional<ContrastColor> find(String name, Theme theme) {
        String value = resolve(name, theme);
        return value == null ? Optional.empty() : ContrastColor.fromAndroidHex(value);
    }

    /** True when the color, or a color it refers to, has its own value in values-night. */
    boolean hasDarkValue(String name) {
        Set<String> visited = new HashSet<>();
        String current = name;
        while (current != null && visited.add(current)) {
            if (changedAtNight.contains(current)) {
                return true;
            }
            current = referencedName(dark.get(current));
        }
        return false;
    }

    /** Follows references such as @color/brand. Returns null for an unknown name or a loop. */
    private String resolve(String name, Theme theme) {
        Map<String, String> values = theme == Theme.DARK ? dark : light;
        Set<String> visited = new HashSet<>();
        String current = name;
        while (visited.add(current)) {
            String value = values.get(current);
            String next = referencedName(value);
            if (next == null) {
                return value == null ? null : SYSTEM_COLORS.getOrDefault(value, value);
            }
            current = next;
        }
        return null;
    }

    private static String referencedName(String value) {
        if (value == null) {
            return null;
        }
        Matcher matcher = REFERENCE.matcher(value);
        return matcher.matches() ? matcher.group(1) : null;
    }

    private static Map<String, String> readValues(File folder) {
        Map<String, String> values = new LinkedHashMap<>();
        File[] files = folder.listFiles((directory, name) -> name.endsWith(".xml"));
        if (files == null) {
            return values;
        }
        Arrays.sort(files);
        for (File file : files) {
            Element root = parse(file);
            for (Node node = root.getFirstChild(); node != null; node = node.getNextSibling()) {
                if (node instanceof Element && isColor((Element) node)) {
                    values.put(((Element) node).getAttribute("name"), node.getTextContent().trim());
                }
            }
        }
        return values;
    }

    private static boolean isColor(Element element) {
        return element.getTagName().equals("color")
                || (element.getTagName().equals("item") && element.getAttribute("type").equals("color"));
    }

    private static Element parse(File file) {
        try {
            DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
            factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
            factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
            factory.setFeature("http://apache.org/xml/features/nonvalidating/load-external-dtd", false);
            DocumentBuilder builder = factory.newDocumentBuilder();
            builder.setErrorHandler(null);
            return builder.parse(file).getDocumentElement();
        } catch (SAXException | IOException e) {
            throw new GradleException("Cannot read the colors in " + file + ": " + e.getMessage(), e);
        } catch (ParserConfigurationException e) {
            throw new IllegalStateException(e);
        }
    }
}
