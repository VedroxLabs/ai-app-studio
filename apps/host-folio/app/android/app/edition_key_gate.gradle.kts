// Host Folio edition key gate (spec "Edition codes", acceptance 6; F-19).
//
// A release app bundle (the Play upload) must embed the REAL Ed25519 public
// key, passed as --dart-define=EDITION_PUBLIC_KEY=hfpk1.<base64url>. The build
// fails when the key is missing, malformed, a test key (hfpk1test. prefix) or
// matches a fingerprint listed in tool/edition_test_keys.txt. Public keys are
// not secret; no private key is ever read here.
//
// Release APKs (CI release-manifest inspection) are not gated: they never go
// to Play, and without a real key the app keeps codes inactive.

fun editionTestFingerprints(): Set<String> {
    val f = rootProject.file("../tool/edition_test_keys.txt")
    if (!f.exists()) return emptySet()
    return f.readLines().map { it.trim() }.filter { it.isNotEmpty() && !it.startsWith("#") }.toSet()
}

fun editionKeyProblem(): String? {
    val raw = (project.findProperty("dart-defines") as String?) ?: ""
    val defines = raw.split(",").filter { it.isNotBlank() }.map {
        try {
            String(java.util.Base64.getDecoder().decode(it))
        } catch (e: IllegalArgumentException) {
            ""
        }
    }
    val value = defines.firstOrNull { it.startsWith("EDITION_PUBLIC_KEY=") }
        ?.substringAfter("=")?.trim() ?: ""
    if (value.isEmpty()) return "EDITION_PUBLIC_KEY is not set (Founder item F-19)."
    if (value.startsWith("hfpk1test.")) return "EDITION_PUBLIC_KEY is a test key."
    if (!value.startsWith("hfpk1.")) return "EDITION_PUBLIC_KEY is malformed."
    val bytes = try {
        java.util.Base64.getUrlDecoder().decode(value.removePrefix("hfpk1."))
    } catch (e: IllegalArgumentException) {
        return "EDITION_PUBLIC_KEY is malformed."
    }
    if (bytes.size != 32) return "EDITION_PUBLIC_KEY is malformed."
    val fingerprint = java.security.MessageDigest.getInstance("SHA-256").digest(bytes)
        .joinToString("") { "%02x".format(it) }
    if (fingerprint in editionTestFingerprints()) {
        return "EDITION_PUBLIC_KEY matches a listed test-key fingerprint."
    }
    return null
}

gradle.taskGraph.whenReady {
    val bundlingRelease = allTasks.any {
        it.project == project && it.name.startsWith("bundle") && it.name.endsWith("Release")
    }
    if (bundlingRelease) {
        editionKeyProblem()?.let {
            throw GradleException(
                "Host Folio release bundle refused: $it Build with " +
                    "--dart-define=EDITION_PUBLIC_KEY=<real public key>, see " +
                    "tool/edition_tool.dart.",
            )
        }
    }
}
