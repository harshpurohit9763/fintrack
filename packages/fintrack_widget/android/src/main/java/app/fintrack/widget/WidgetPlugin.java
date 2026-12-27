package app.fintrack.widget;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProviderInfo;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.Map;

/** A plugin, so it is also there for reminder buttons, which run without an activity. */
public class WidgetPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler {
    /** Read by SummaryWidget in the app. */
    private static final String PREFS = "widget";

    private Context context;
    private MethodChannel channel;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "app.fintrack/widget");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        if (!call.method.equals("update")) {
            result.notImplemented();
            return;
        }
        SharedPreferences.Editor prefs =
                context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().clear();
        Map<String, String> data = call.arguments();
        if (data != null) data.forEach(prefs::putString);
        // On disk before the broadcast, as the process may end right after.
        prefs.commit();
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        for (AppWidgetProviderInfo info :
                manager.getInstalledProvidersForPackage(context.getPackageName(), null)) {
            context.sendBroadcast(new Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .setComponent(info.provider)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS,
                            manager.getAppWidgetIds(info.provider)));
        }
        result.success(null);
    }
}
