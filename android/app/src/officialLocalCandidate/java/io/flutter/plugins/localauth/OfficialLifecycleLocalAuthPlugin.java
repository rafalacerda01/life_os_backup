package io.flutter.plugins.localauth;

import io.flutter.plugins.localauth.AuthenticationHelper.AuthCompletionHandler;
import kotlin.Result;
import kotlin.Unit;
import kotlin.jvm.functions.Function1;

/** Completes a request whose Activity has been detached permanently. */
public class OfficialLifecycleLocalAuthPlugin extends LocalAuthPlugin {
  // The Android lifecycle and the Pigeon and BiometricPrompt callbacks use the main thread.
  private PendingAuthentication pending;

  private record PendingAuthentication(Function1<? super Result<AuthResult>, Unit> reply) {}

  @Override
  public AuthCompletionHandler createAuthCompletionHandler(
      Function1<? super Result<AuthResult>, Unit> callback) {
    PendingAuthentication request = new PendingAuthentication(callback);
    pending = request;
    return result -> {
      // Check ownership before the upstream callback can clear a newer request's active flag.
      if (pending != request) return;
      pending = null;
      super.onAuthenticationCompleted(callback, result);
    };
  }

  @Override
  public void onDetachedFromActivity() {
    super.onDetachedFromActivity();
    if (pending != null) stopAuthentication();
  }

  @Override
  public boolean stopAuthentication() {
    PendingAuthentication request = pending;
    pending = null;
    boolean stopped = super.stopAuthentication();
    if (request != null) {
      // An Android cancellation error must not leave the request active on the old Activity.
      authInProgress.set(false);
      ResultUtilsKt.completeWithValue(
          request.reply(), new AuthResult(AuthResultCode.SYSTEM_CANCELED, null));
    }
    return stopped;
  }
}
