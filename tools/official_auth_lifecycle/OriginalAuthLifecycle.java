package io.flutter.plugins.localauth;

import androidx.fragment.app.FragmentActivity;
import io.flutter.plugins.localauth.AuthenticationHelper.AuthCompletionHandler;
import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.List;
import kotlin.Result;
import kotlin.Unit;
import kotlin.jvm.functions.Function1;

public final class OriginalAuthLifecycle {
  static final AuthOptions OPTIONS = new AuthOptions(false, true, false);
  static final AuthStrings STRINGS = new AuthStrings("Fixture", "Fixture", "Cancelar", "Fixture");

  static void bind(LocalAuthPlugin plugin) throws ReflectiveOperationException {
    Field field = LocalAuthPlugin.class.getDeclaredField("activity");
    field.setAccessible(true);
    field.set(plugin, new FragmentActivity());
  }

  static AuthResult terminal(AuthResultCode code) {
    return new AuthResult(code, null);
  }

  static Function1<Result<AuthResult>, Unit> record(List<AuthResultCode> dispositions) {
    return boxed -> {
      try {
        AuthResult value = (AuthResult) Result.class.getMethod("unbox-impl").invoke(boxed);
        dispositions.add(value.getCode());
        return Unit.INSTANCE;
      } catch (ReflectiveOperationException error) {
        throw new AssertionError(error);
      }
    };
  }

  static void check(boolean condition, String problem) {
    if (!condition) throw new AssertionError(problem);
  }

  static final class Upstream extends LocalAuthPlugin {
    final List<AuthCompletionHandler> dispatched = new ArrayList<>();
    @Override public boolean isDeviceSupported() { return true; }
    @Override public boolean canAuthenticateWithDeviceCredential() { return true; }
    @Override public void sendAuthenticationRequest(AuthOptions options, AuthStrings strings,
        boolean allowCredentials, AuthCompletionHandler completion) {
      dispatched.add(completion);
    }
  }

  public static void main(String[] args) throws Exception {
    Upstream plugin = new Upstream();
    List<AuthResultCode> a = new ArrayList<>();
    List<AuthResultCode> b = new ArrayList<>();
    bind(plugin);
    plugin.authenticate(OPTIONS, STRINGS, record(a));
    check(plugin.authInProgress.get() && plugin.dispatched.size() == 1, "original request not armed");
    plugin.onDetachedFromActivity();
    check(plugin.getActivity() == null && plugin.authInProgress.get() && a.isEmpty(),
        "definitive detach should reproduce the original orphaned request");
    bind(plugin);
    plugin.authenticate(OPTIONS, STRINGS, record(b));
    check(b.equals(List.of(AuthResultCode.ALREADY_IN_PROGRESS)) && a.isEmpty() &&
       plugin.dispatched.size() == 1, "new request was not blocked by the orphan");
    plugin.dispatched.get(0).complete(terminal(AuthResultCode.USER_CANCELED));
    check(a.equals(List.of(AuthResultCode.USER_CANCELED)) && !plugin.authInProgress.get(),
        "the original terminal callback should be the missing control");
    System.out.println("OBSERVED_V22_CAUSE: definitive detach clears its Activity, leaves A unresolved and authInProgress set; B returns ALREADY_IN_PROGRESS without dispatch; A terminal callback is the control that releases the gate.");
  }
}
