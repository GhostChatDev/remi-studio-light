// Asks Google's own checker (apksig, Apache licence) whether phones will take an APK:  java -cp apksig.jar Check.java app.apk
import com.android.apksig.ApkVerifier;
import java.io.File;
import java.security.MessageDigest;

public class Check {
    public static void main(String[] words) throws Exception {
        ApkVerifier.Result r = new ApkVerifier.Builder(new File(words[0])).build().verify();
        r.getErrors().forEach(e -> System.out.println("ERROR " + e));
        r.getV2SchemeSigners().forEach(s -> s.getErrors().forEach(e -> System.out.println("ERROR v2 " + e)));
        r.getV3SchemeSigners().forEach(s -> s.getErrors().forEach(e -> System.out.println("ERROR v3 " + e)));
        r.getWarnings().forEach(w -> System.out.println("warning " + w));
        if (!r.getSignerCertificates().isEmpty()) {
            StringBuilder sum = new StringBuilder();
            for (byte b : MessageDigest.getInstance("SHA-256").digest(r.getSignerCertificates().get(0).getEncoded())) sum.append(String.format("%02x", b));
            System.out.println("signed by " + r.getSignerCertificates().get(0).getSubjectX500Principal() + " " + sum);
        }
        System.out.println((r.isVerified() ? "VERIFIED" : "NOT VERIFIED") + " v1 " + r.isVerifiedUsingV1Scheme() + " v2 " + r.isVerifiedUsingV2Scheme() + " v3 " + r.isVerifiedUsingV3Scheme());
        System.exit(r.isVerified() ? 0 : 1);
    }
}
