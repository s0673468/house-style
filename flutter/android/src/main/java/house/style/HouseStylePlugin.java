package house.style;

import android.app.Activity;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.ArrayList;
import java.util.List;

/**
 * Tells HouseOpening when Android's launch screen has left. The opening starts with the letter from that screen, and
 * Android keeps its own copy on top for a moment after the first frame, which would hide the start.
 */
public final class HouseStylePlugin
        implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private MethodChannel channel;
    private final List<MethodChannel.Result> waiting = new ArrayList<>();
    private boolean fromIcon;

    /** Whether the launch screen had the letter on it. Null while that screen is still there. */
    private Boolean left;

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        switch (call.method) {
            case "fromIcon":
                result.success(fromIcon);
                break;
            case "left":
                if (left == null) waiting.add(result);
                else result.success(left);
                break;
            default:
                result.notImplemented();
        }
    }

    private void leave(boolean letter) {
        left = letter;
        for (MethodChannel.Result result : waiting) result.success(letter);
        waiting.clear();
    }

    @Override
    public void onAttachedToActivity(ActivityPluginBinding binding) {
        Activity activity = binding.getActivity();
        Intent intent = activity.getIntent();
        fromIcon = intent != null && Intent.ACTION_MAIN.equals(intent.getAction());
        binding.addOnSaveStateListener(new ActivityPluginBinding.OnSaveInstanceStateListener() {
            @Override
            public void onSaveInstanceState(Bundle state) {}

            @Override
            public void onRestoreInstanceState(Bundle state) {
                // The person comes back to where they were.
                if (state != null) fromIcon = false;
            }
        });
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            // There the launch screen goes with the first frame.
            leave(true);
            return;
        }
        if (!fromIcon) {
            // From a reminder, a widget or a link the page is there at once. The listener below would hold the launch
            // screen a moment longer and let it flash over that page.
            leave(false);
            return;
        }
        activity.getSplashScreen().setOnExitAnimationListener(screen -> {
            boolean letter = screen.getIconView() != null;
            screen.remove();
            leave(letter);
        });
    }

    @Override
    public void onReattachedToActivityForConfigChanges(ActivityPluginBinding binding) {}

    @Override
    public void onDetachedFromActivityForConfigChanges() {}

    @Override
    public void onDetachedFromActivity() {}

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), "house.style/launch");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        waiting.clear();
    }
}
