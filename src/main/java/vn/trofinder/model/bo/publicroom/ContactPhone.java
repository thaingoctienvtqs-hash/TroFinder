package vn.trofinder.model.bo.publicroom;

import java.util.LinkedHashSet;
import java.util.Set;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

public final class ContactPhone {
    private static final String SEPARATOR = "[\\p{Zs}\\t()./-]";
    private static final Pattern VALID = Pattern.compile("\\+?[0-9]{8,15}");
    private static final Pattern SEPARATORS = Pattern.compile(SEPARATOR);

    private final String original;
    private final String normalized;
    private final String masked;
    private final Pattern repetitions;

    public ContactPhone(String original) {
        this.original = original == null ? "" : original.strip();
        String number = SEPARATORS.matcher(this.original).replaceAll("");
        if (number.startsWith("0084")) {
            number = "+84" + number.substring(4);
        }
        normalized = VALID.matcher(number).matches() ? number : null;
        masked = normalized == null
                ? null : normalized.replace("+", "").substring(0, 3) + "****";
        repetitions = normalized == null ? null : matchingVariants(normalized);
    }

    public String display(boolean full) {
        return full ? normalized : masked;
    }

    public boolean occursIn(String text) {
        return text != null && (!original.isEmpty() && text.contains(original)
                || repetitions != null && repetitions.matcher(text).find());
    }

    String redact(String text) {
        if (text == null) {
            return null;
        }
        String replacement = masked == null ? "****" : masked;
        if (repetitions != null) {
            return repetitions.matcher(text).replaceAll(replacement).replace(original, replacement);
        }
        return original.isEmpty() ? text : text.replace(original, replacement);
    }

    private static Pattern matchingVariants(String number) {
        Set<String> variants = new LinkedHashSet<>();
        variants.add(number);
        if (number.startsWith("+84") && (number.length() == 12 || number.length() == 13)) {
            variants.add("0" + number.substring(3));
            variants.add("0084" + number.substring(3));
        } else if (number.startsWith("0") && (number.length() == 10 || number.length() == 11)) {
            variants.add("+84" + number.substring(1));
            variants.add("0084" + number.substring(1));
        }
        String choices = variants.stream()
                .map(variant -> variant.chars().mapToObj(ch -> Pattern.quote(String.valueOf((char) ch)))
                        .collect(Collectors.joining(SEPARATOR + "*")))
                .collect(Collectors.joining("|"));
        return Pattern.compile("(?<![0-9])(?:" + choices + ")(?![0-9])");
    }
}
