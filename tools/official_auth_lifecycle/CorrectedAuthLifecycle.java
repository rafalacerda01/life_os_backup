package io.flutter.plugins.localauth;

import static io.flutter.plugins.localauth.OriginalAuthLifecycle.OPTIONS;
import static io.flutter.plugins.localauth.OriginalAuthLifecycle.STRINGS;
import static io.flutter.plugins.localauth.OriginalAuthLifecycle.bind;
import static io.flutter.plugins.localauth.OriginalAuthLifecycle.check;
import static io.flutter.plugins.localauth.OriginalAuthLifecycle.record;
import static io.flutter.plugins.localauth.OriginalAuthLifecycle.terminal;

import io.flutter.plugins.localauth.AuthenticationHelper.AuthCompletionHandler;
import java.util.ArrayList;
import java.util.List;

public final class CorrectedAuthLifecycle {
  static final class Fixture extends OfficialLifecycleLocalAuthPlugin {
    final List<AuthCompletionHandler> dispatched = new ArrayList<>();
    @Override public boolean isDeviceSupported() { return true; }
    @Override public boolean canAuthenticateWithDeviceCredential() { return true; }
    @Override public void sendAuthenticationRequest(AuthOptions options, AuthStrings strings,
        boolean allowCredentials, AuthCompletionHandler completion) {
      dispatched.add(completion);
    }
  }

  public static void main(String[] args) throws Exception {
    Fixture plugin = new Fixture();
    bind(plugin);
    List<AuthResultCode> normal = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(normal));
    plugin.dispatched.get(0).complete(terminal(AuthResultCode.SUCCESS));
    check(normal.equals(List.of(AuthResultCode.SUCCESS)), "normal valid credential");

    List<AuthResultCode> cancelled = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(cancelled));
    plugin.dispatched.get(1).complete(terminal(AuthResultCode.USER_CANCELED));
    check(cancelled.equals(List.of(AuthResultCode.USER_CANCELED)), "normal cancellation");

    List<AuthResultCode> refused = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(refused));
    plugin.dispatched.get(2).complete(terminal(AuthResultCode.NEGATIVE_BUTTON));
    check(refused.equals(List.of(AuthResultCode.NEGATIVE_BUTTON)), "non-success must remain non-success");

    List<AuthResultCode> a = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(a));
    AuthCompletionHandler oldResult = plugin.dispatched.get(3);
    plugin.onDetachedFromActivity();
    plugin.onDetachedFromActivity();
    check(a.equals(List.of(AuthResultCode.SYSTEM_CANCELED)) && !plugin.authInProgress.get(),
        "permanent detach must resolve A exactly once and release the native gate");
    check(plugin.getActivity() == null, "the old Activity must be detached");

    bind(plugin);
    List<AuthResultCode> b = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(b));
    check(plugin.dispatched.size() == 5 && b.isEmpty(), "B must dispatch a new request");
    oldResult.complete(terminal(AuthResultCode.SUCCESS));
    oldResult.complete(terminal(AuthResultCode.USER_CANCELED));
    check(plugin.authInProgress.get() && b.isEmpty() && a.size() == 1,
        "stale callbacks must neither complete A twice nor consume B's active flag");
    AuthCompletionHandler currentResult = plugin.dispatched.get(4);
    currentResult.complete(terminal(AuthResultCode.SUCCESS));
    currentResult.complete(terminal(AuthResultCode.SUCCESS));
    check(b.equals(List.of(AuthResultCode.SUCCESS)), "the current reply must be delivered once");

    List<AuthResultCode> config = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(config));
    plugin.onDetachedFromActivityForConfigChanges();
    check(plugin.authInProgress.get() && config.isEmpty(), "temporary configuration detach must keep contract");
    bind(plugin);
    plugin.dispatched.get(5).complete(terminal(AuthResultCode.SYSTEM_CANCELED));
    check(config.equals(List.of(AuthResultCode.SYSTEM_CANCELED)), "configuration completion follows the upstream request");

    List<AuthResultCode> stopped = new ArrayList<>();
    plugin.authenticate(OPTIONS, STRINGS, record(stopped));
    check(plugin.stopAuthentication(), "explicit platform cancellation");
    plugin.dispatched.get(6).complete(terminal(AuthResultCode.SUCCESS));
    check(stopped.equals(List.of(AuthResultCode.SYSTEM_CANCELED)) && !plugin.authInProgress.get(),
        "explicit stop completes once and ignores any late positive result");

    System.out.println("PASS normal success, negative result and normal cancellation");
    System.out.println("PASS permanent detach resolves A, releases B and ignores stale and duplicate callbacks");
    System.out.println("PASS temporary configuration detach retains original semantics");
    System.out.println("PASS explicit cancellation and late success isolation");
  }
}
