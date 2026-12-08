package com.rafalacerda.lifeos.commercial;

import android.os.SystemClock;
import android.provider.Settings;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.math.BigInteger;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.security.KeyStore;
import java.security.Signature;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.util.Map;

public final class CommercialInstallationPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final String KEYSTORE = "AndroidKeyStore";
    private static final String ALIAS = "lifeos.commercial.installation.p256.v1";
    private MethodChannel channel;
    private android.content.Context context;

    @Override public void onAttachedToEngine(FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "lifeos.commercial.installation");
        channel.setMethodCallHandler(this);
    }

    @Override public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        channel = null;
        context = null;
    }

    @Override public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        try {
            switch (call.method) {
                case "publicKey":
                    ECPublicKey key = (ECPublicKey) key().getCertificate().getPublicKey();
                    result.success(Map.of("kty", "EC", "crv", "P-256",
                            "x", encoded(coordinate(key.getW().getAffineX())),
                            "y", encoded(coordinate(key.getW().getAffineY()))));
                    return;
                case "time":
                    int boot = Settings.Global.getInt(context.getContentResolver(), Settings.Global.BOOT_COUNT, -1);
                    result.success(Map.of("boot", boot, "elapsed", SystemClock.elapsedRealtime()));
                    return;
                case "sign":
                    if (!(call.arguments instanceof String message) || message.length() > 1024 ||
                            !message.startsWith("[\"life-os-commercial-proof-v1\",\"POST\",\"/commercial/")) {
                        result.error("COMMERCIAL_PROOF_INVALID", null, null);
                        return;
                    }
                    Signature signature = Signature.getInstance("SHA256withECDSA");
                    signature.initSign(key().getPrivateKey());
                    signature.update(message.getBytes(StandardCharsets.UTF_8));
                    result.success(encoded(p1363(signature.sign())));
                    return;
                default:
                    result.notImplemented();
            }
        } catch (Exception ignored) {
            result.error("COMMERCIAL_INSTALLATION_UNAVAILABLE", null, null);
        }
    }

    private static synchronized KeyStore.PrivateKeyEntry key() throws Exception {
        KeyStore store = KeyStore.getInstance(KEYSTORE);
        store.load(null);
        if (!store.containsAlias(ALIAS)) {
            KeyPairGenerator generator = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, KEYSTORE);
            generator.initialize(new KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_SIGN)
                    .setAlgorithmParameterSpec(new ECGenParameterSpec("secp256r1"))
                    .setDigests(KeyProperties.DIGEST_SHA256)
                    .build());
            generator.generateKeyPair();
        }
        return (KeyStore.PrivateKeyEntry) store.getEntry(ALIAS, null);
    }

    private static String encoded(byte[] value) {
        return Base64.encodeToString(value, Base64.NO_WRAP | Base64.NO_PADDING | Base64.URL_SAFE);
    }

    private static byte[] coordinate(BigInteger value) {
        if (value.signum() < 0 || value.bitLength() > 256) throw new IllegalArgumentException();
        byte[] bytes = value.toByteArray();
        int count = Math.min(bytes.length, 32);
        byte[] output = new byte[32];
        System.arraycopy(bytes, bytes.length - count, output, 32 - count, count);
        return output;
    }

    static byte[] p1363(byte[] der) {
        if (der.length < 8 || der.length > 72 || der[0] != 0x30 || der[1] != der.length - 2 ||
                der[2] != 0x02) throw new IllegalArgumentException();
        int rEnd = 4 + der[3];
        if (rEnd < 5 || rEnd + 3 > der.length || der[rEnd] != 0x02 ||
                rEnd + 2 + der[rEnd + 1] != der.length) throw new IllegalArgumentException();
        byte[] output = new byte[64];
        byte[] r = coordinate(new BigInteger(der, 4, rEnd - 4));
        byte[] s = coordinate(new BigInteger(der, rEnd + 2, der.length - rEnd - 2));
        System.arraycopy(r, 0, output, 0, 32);
        System.arraycopy(s, 0, output, 32, 32);
        return output;
    }
}
