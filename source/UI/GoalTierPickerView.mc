//
//  GoalTierPickerView.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 12/7/26.
//

import Toybox.Lang;
import Toybox.WatchUi;

// On-wrist Season 8–9 benchmark tier selector (Median / Top 25% / Top 10% /
// Seoul Avg). Persists selection in GoalStore when no phone-pushed goal
// override is active. Accessible both from HomeView and mid-workout via
// ActionMenu.
class GoalTierPickerView extends WheelView {

    private var _workoutView as ActiveWorkoutView?;

    function initialize(workoutView as ActiveWorkoutView?) {
        WheelView.initialize("GOAL TIER");
        _workoutView = workoutView;
        header2 = "SEASON 8-9";
        header2Color = Palette.GREY;
        hintLabel = "OK";

        var current = GoalStore.getTier();
        var tiers = PaceReference.allTiers();
        var list = [] as Array<Dictionary>;
        var div = _previewDivision();

        for (var i = 0; i < tiers.size(); i += 1) {
            var t = tiers[i] as String;
            var isActive = t.equals(current);
            var secs = PaceReference.referenceTotalSecondsForTier(div, t);
            var clock = Styles.formatClock(secs.toLong() * 1000l);
            var prefix = (_workoutView != null) ? "TARGET " : "M OPEN ";
            var sub = prefix + clock + (isActive ? " · ON" : "");
            list.add({
                :id => t,
                :title => PaceReference.tierLabel(t),
                :sub => sub
            });
            if (isActive) {
                selected = i;
            }
        }
        setItems(list);
    }

    private function _previewDivision() as String? {
        if (_workoutView != null) {
            var tpl = ((_workoutView as ActiveWorkoutView).engine as WorkoutEngine).template as Dictionary;
            return tpl[WorkoutTemplate.DIVISION] as String?;
        }
        return HyroxDivision.MEN_OPEN_SINGLE;
    }

    function activate() as Void {
        var id = selectedId();
        if (id == null) { return; }
        GoalStore.setTier(id);
        if (_workoutView != null) {
            (_workoutView as ActiveWorkoutView).reloadGoal();
        }
        HomeViewRegistry.refreshIfVisible();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function back() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
