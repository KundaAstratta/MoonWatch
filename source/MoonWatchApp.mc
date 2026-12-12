import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MoonWatchApp extends Application.AppBase {

    private var _view as MoonWatchView?;

    function initialize() {
        AppBase.initialize();
        _view = null;
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Called when the user changes a setting in Garmin Connect
    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as MoonWatchView).applyChronoSettings();
            (_view as MoonWatchView).applyHemisphereSettings();
        }
        WatchUi.requestUpdate();
    }

    // Réglages sur la montre (menu du cadran) : chrono et hémisphère.
    // AppBase.getSettingsView n'est utilisé que par les cadrans et champs de données.
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var menu = MoonWatchSettings.buildMainMenu();
        return [menu, new MoonWatchSettingsMenuDelegate()];
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new MoonWatchView();
        _view = view;
        var delegate = new MoonWatchDelegate();
        return [view, delegate];
    }

}
