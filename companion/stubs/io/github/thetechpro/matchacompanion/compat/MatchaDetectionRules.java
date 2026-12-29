package io.github.thetechpro.matchacompanion.compat;

import java.util.List;

/** Compile-time stub of Companion 1.5.6's runtime class. Not included in the built jar. */
public final class MatchaDetectionRules {
    public static final List<Profile> PROFILES = null;
    private MatchaDetectionRules() {}
    public static Profile parse(String text, String minecraft) { return null; }
    public static Selection select(String mcVersion, String datapackDescription, Profile worldSignatureMatch, boolean worldHasMatchaEnchants, String installedModVersion) { return null; }
    public record Profile(String id, String matcha, String minecraft) {}
    public record Selection(Profile profile, String source, String detail) {}
}
