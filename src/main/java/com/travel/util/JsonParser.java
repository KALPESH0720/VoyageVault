package com.travel.util;

import java.util.*;
import java.util.regex.*;

/**
 * Lightweight JSON field extractor using regex.
 * Avoids needing Jackson or Gson — works with standard JDK only.
 *
 * Handles:
 *   - String fields:  "key": "value"
 *   - Number fields:  "key": 123  or  "key": 12.34
 *   - Boolean fields: "key": true/false
 *   - Nested objects: "key": { ... }
 *   - Arrays of objects: "key": [ {...}, {...} ]
 */
public class JsonParser {

    /** Extract a string value for a given key */
    public static String getString(String json, String key) {
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"");
        Matcher m = p.matcher(json);
        return m.find() ? m.group(1) : "";
    }

    /** Extract a numeric value for a given key (returned as string) */
    public static String getNumber(String json, String key) {
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)");
        Matcher m = p.matcher(json);
        return m.find() ? m.group(1) : "";
    }

    /** Extract a boolean value for a given key */
    public static boolean getBoolean(String json, String key) {
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*(true|false)");
        Matcher m = p.matcher(json);
        return m.find() && "true".equals(m.group(1));
    }

    /**
     * Extract the raw JSON string of an array for a given key.
     * Returns the bracket-delimited [...] content including brackets.
     */
    public static String getArray(String json, String key) {
        int idx = json.indexOf("\"" + key + "\"");
        if (idx < 0) return "[]";
        int start = json.indexOf('[', idx);
        if (start < 0) return "[]";
        int depth = 0;
        for (int i = start; i < json.length(); i++) {
            char c = json.charAt(i);
            if (c == '[') depth++;
            else if (c == ']') { depth--; if (depth == 0) return json.substring(start, i + 1); }
        }
        return "[]";
    }

    /**
     * Split a JSON array string into individual object strings.
     * Input:  [ {...}, {...}, {...} ]
     * Output: List of "{...}", "{...}", "{...}"
     */
    public static List<String> splitArray(String arrayJson) {
        List<String> items = new ArrayList<>();
        if (arrayJson == null || arrayJson.trim().equals("[]")) return items;

        int depth = 0;
        int start = -1;
        for (int i = 0; i < arrayJson.length(); i++) {
            char c = arrayJson.charAt(i);
            if (c == '{') {
                if (depth == 0) start = i;
                depth++;
            } else if (c == '}') {
                depth--;
                if (depth == 0 && start >= 0) {
                    items.add(arrayJson.substring(start, i + 1));
                    start = -1;
                }
            }
        }
        return items;
    }

    /**
     * Get all string values for a repeated key across a JSON blob.
     * Useful for extracting all airline names, prices etc.
     */
    public static List<String> getAllStrings(String json, String key) {
        List<String> results = new ArrayList<>();
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"");
        Matcher m = p.matcher(json);
        while (m.find()) results.add(m.group(1));
        return results;
    }

    /** Get all numeric values for a repeated key */
    public static List<String> getAllNumbers(String json, String key) {
        List<String> results = new ArrayList<>();
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)");
        Matcher m = p.matcher(json);
        while (m.find()) results.add(m.group(1));
        return results;
    }
}
