import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Réglages sur la montre (menu du cadran, via AppBase.getSettingsView).
// Écrit les mêmes propriétés que Garmin Connect (chronoState, hemisphere),
// puis applique immédiatement via MoonWatchApp.onSettingsChanged().
//
// Structure : menu principal (2 entrées, valeur courante en sous-titre)
// → sous-menu de choix pour chaque réglage.
module MoonWatchSettings {

    const ITEM_CHRONO     = :chrono;
    const ITEM_HEMISPHERE = :hemisphere;

    // Libellés des valeurs, dans l'ordre des valeurs de propriété (0, 1, 2…)
    function chronoLabels() as Array<String> {
        return [
            WatchUi.loadResource(Rez.Strings.ChronoStateStopped) as String,
            WatchUi.loadResource(Rez.Strings.ChronoStateRunning) as String,
            WatchUi.loadResource(Rez.Strings.ChronoStatePaused) as String
        ] as Array<String>;
    }

    function hemisphereLabels() as Array<String> {
        return [
            WatchUi.loadResource(Rez.Strings.HemisphereNorth) as String,
            WatchUi.loadResource(Rez.Strings.HemisphereSouth) as String
        ] as Array<String>;
    }

    // Valeur entière d'une propriété, bornée à [0, count[ (0 par défaut).
    function readIndex(key as String, count as Number) as Number {
        var val = Application.Properties.getValue(key);
        if (val instanceof Number && (val as Number) >= 0 && (val as Number) < count) {
            return val as Number;
        }
        return 0;
    }

    // Menu principal : une entrée par réglage, valeur courante en sous-titre.
    function buildMainMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({
            :title => WatchUi.loadResource(Rez.Strings.SettingsTitle) as String
        });
        var chrono = chronoLabels();
        var hemi   = hemisphereLabels();
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.ChronoStateTitle) as String,
            chrono[readIndex("chronoState", chrono.size())],
            ITEM_CHRONO, null));
        menu.addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.HemisphereTitle) as String,
            hemi[readIndex("hemisphere", hemi.size())],
            ITEM_HEMISPHERE, null));
        return menu;
    }

    // Sous-menu de choix : identifiant d'item = valeur de la propriété.
    function buildChoiceMenu(title as String, labels as Array<String>) as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => title });
        for (var i = 0; i < labels.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(labels[i], null, i, null));
        }
        return menu;
    }
}

// Délégué du menu principal : ouvre le sous-menu du réglage choisi.
class MoonWatchSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        var labels;
        var key;
        if (id == MoonWatchSettings.ITEM_CHRONO) {
            labels = MoonWatchSettings.chronoLabels();
            key = "chronoState";
        } else if (id == MoonWatchSettings.ITEM_HEMISPHERE) {
            labels = MoonWatchSettings.hemisphereLabels();
            key = "hemisphere";
        } else {
            return;
        }
        var sub = MoonWatchSettings.buildChoiceMenu(item.getLabel(), labels);
        sub.setFocus(MoonWatchSettings.readIndex(key, labels.size()));
        WatchUi.pushView(sub,
            new MoonWatchSettingsChoiceDelegate(key, labels, item),
            WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Délégué d'un sous-menu de choix : enregistre la valeur, l'applique au
// cadran, met à jour le sous-titre du menu principal et revient.
class MoonWatchSettingsChoiceDelegate extends WatchUi.Menu2InputDelegate {

    private var _key as String;
    private var _labels as Array<String>;
    private var _parentItem as WatchUi.MenuItem;

    function initialize(key as String, labels as Array<String>, parentItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _key = key;
        _labels = labels;
        _parentItem = parentItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var value = item.getId() as Number;
        Application.Properties.setValue(_key, value);
        // setValue ne déclenche pas onSettingsChanged : on l'appelle nous-mêmes
        // pour appliquer tout de suite (chrono, hémisphère).
        (Application.getApp() as MoonWatchApp).onSettingsChanged();
        _parentItem.setSubLabel(_labels[value]);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
