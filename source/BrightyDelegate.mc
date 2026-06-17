import Toybox.Lang;
import Toybox.WatchUi;
using Toybox.System;
using Toybox.Application as App;

class BrightyDelegate extends WatchUi.BehaviorDelegate {
    var _view;

    function initialize(v as WatchUi.View) {
        WatchUi.BehaviorDelegate.initialize();
        _view = v;
    }

    // pass the keys to the View
    function onKey(keyEvent as WatchUi.KeyEvent) as Lang.Boolean {
        return _view.onKey(keyEvent.getKey());
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        return _view.onTap(clickEvent);
    }

    // Triggered by the on-screen menu button (e.g. the "⋮" icon on Edge devices)
    function onMenu() as Boolean {
        SettingsMenu.open();
        return true;
    }

    function onBack() as Boolean {
        Utils.turnOnBacklight(1.0, 0);
        System.exit();
    }
}
