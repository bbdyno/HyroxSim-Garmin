//
//  ResultView.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 4/19/26.
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Finish summary, shared by ResultView and the natural-finish state of
// ActiveWorkoutView. Everything is computed once — a finished engine no
// longer changes.
//
//          FINISH            caption ("ENDED EARLY" when cut short)
//         1:14:32            total time — the hero
//          -0:28             against the goal (emerald ahead / coral behind)
//   ───────────────────
//   ▌ RUN          41:40     Run / RoxZone / Station phase totals
//   ▌ ROX           6:15
//   ▌ STA          39:54
//
// The ring shows every block emerald (beat its goal) or coral (did not).
class ResultSummary {

    public var states as Array<Number>;
    public var totalMs as Long;
    public var deltaMs as Long;
    public var complete as Boolean;

    public var runMs as Long;
    public var roxMs as Long;
    public var stationMs as Long;
    public var runTargetMs as Long;
    public var roxTargetMs as Long;
    public var stationTargetMs as Long;
    public var hasRox as Boolean;

    public var worstName as String?;
    public var worstDeltaMs as Long;
    public var worstTargetMs as Long;
    public var worstLine as String?;
    public var worstBehind as Boolean;

    function initialize(engine as WorkoutEngine, goal as Dictionary) {
        var segs = (engine.template as Dictionary)[WorkoutTemplate.SEGMENTS] as Array<Dictionary>;
        var records = engine.records as Array;
        var targets = goal[GoalStore.TARGET_SEGMENTS_MS] as Array?;

        states = RingModel.blockStates(
            RingModel.blockMap(segs), RingModel.durations(records), targets, null);
        totalMs = engine.totalElapsedMs(ActiveWorkoutView.nowMs());
        complete = records.size() >= segs.size();
        deltaMs = RingModel.finishDeltaMs(
            totalMs, records.size(), segs.size(), targets,
            (goal[GoalStore.TARGET_TOTAL_MS] as Number or Long).toLong());

        runMs = 0l;
        roxMs = 0l;
        stationMs = 0l;
        runTargetMs = 0l;
        roxTargetMs = 0l;
        stationTargetMs = 0l;
        hasRox = false;

        for (var i = 0; i < records.size(); i += 1) {
            var rec = records[i] as Dictionary;
            var type = rec[SegmentRecord.TYPE] as String;
            var dur = SegmentRecord.activeDurationMs(rec);
            var tgt = (targets != null && i < targets.size() && targets[i] != null)
                ? (targets[i] as Number or Long).toLong() : 0l;

            if (type.equals(SegmentType.RUN)) {
                runMs += dur;
                runTargetMs += tgt;
            } else if (type.equals(SegmentType.ROX_ZONE)) {
                hasRox = true;
                roxMs += dur;
                roxTargetMs += tgt;
            } else if (type.equals(SegmentType.STATION)) {
                stationMs += dur;
                stationTargetMs += tgt;
            }
        }

        worstName = null;
        worstDeltaMs = 0l;
        worstTargetMs = 0l;
        worstLine = null;
        worstBehind = false;
        var worst = RingModel.worstStation(records, targets);
        if (worst >= 0 && worst < segs.size()) {
            var kind = (segs[worst] as Dictionary)[WorkoutSegment.STATION_KIND];
            var targetMs = ((targets as Array)[worst] as Number or Long).toLong();
            var delta = SegmentRecord.activeDurationMs(records[worst] as Dictionary) - targetMs;
            var name = (kind != null ? StationKind.shortName(kind as String) : "STATION");
            worstName = name;
            worstDeltaMs = delta;
            worstTargetMs = targetMs;
            worstLine = name + " " + Styles.formatDelta(delta);
            worstBehind = delta > 0l;
        }
    }

    function draw(dc as Graphics.Dc) as Void {
        var cap = Fonts.cap();
        Ring.draw(dc, states, states.size(), null);
        Ui.text(dc, 100, 42, cap, Palette.GREY,
            complete ? "FINISH" : "ENDED EARLY", Ui.CENTER);
        Ui.text(dc, 100, 81, Fonts.big(), Styles.COLOR_TEXT,
            Styles.formatClock(totalMs), Ui.CENTER);
        Ui.text(dc, 100, 109, Fonts.mid(), Styles.colorForDelta(deltaMs),
            Styles.formatDelta(deltaMs), Ui.CENTER);

        // Keep horizontal span inside x=44..143 so SAVE (y=62) and DONE (y=138)
        // button hints remain unobstructed on all round panels down to 260 px.
        Ui.hairline(dc, 122, 44, 143);
        _drawSplitSummaryRow(dc, 132, Palette.CYAN, "RUN",
            Styles.formatClock(runMs), Styles.COLOR_TEXT);
        _drawSplitSummaryRow(dc, 144.5, Palette.CORAL, "ROX",
            hasRox ? Styles.formatClock(roxMs) : "--",
            hasRox ? Styles.COLOR_TEXT : Palette.DIM);
        _drawSplitSummaryRow(dc, 157, Palette.GOLD, "STA",
            Styles.formatClock(stationMs), Styles.COLOR_TEXT);
    }

    private function _drawSplitSummaryRow(
            dc as Graphics.Dc,
            yUnits as Numeric,
            accentColor as Number,
            label as String,
            value as String,
            valueColor as Number) as Void {
        var cap = Fonts.cap();
        dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.px(dc, 44), Ui.px(dc, yUnits - 4), Ui.px(dc, 2.5), Ui.px(dc, 8));
        Ui.text(dc, 50, yUnits, cap, accentColor, label, Ui.LEFT);
        Ui.text(dc, 143, yUnits, cap, valueColor, value, Ui.RIGHT);
    }
}

// Post-workout screen (End workout → here).
//   Page 0: Finish summary (total, goal delta, Run / Rox / Station totals)
//   Page 1: Breakdown (Run / RoxZone / Station vs goal deltas + slowest station)
//   Page 2+: Individual segment splits, 4 rows per page
class ResultView extends WatchUi.View {

    static const ROWS_PER_PAGE = 4;

    public var engine;
    private var _goal as Dictionary;
    private var _summary as ResultSummary;
    private var _page as Number;

    function initialize(eng as WorkoutEngine) {
        View.initialize();
        engine = eng;
        _goal = GoalStore.resolve(eng.template);
        _summary = new ResultSummary(eng, _goal);
        _page = 0;
    }

    function pageCount() as Number {
        var rows = ((engine as WorkoutEngine).records as Array).size();
        return 2 + (rows + ROWS_PER_PAGE - 1) / ROWS_PER_PAGE;
    }

    // Moves by whole pages; clamps at both ends.
    function scrollBy(deltaPages as Number) as Void {
        var target = _page + deltaPages;
        var last = pageCount() - 1;
        if (target < 0) { target = 0; }
        if (target > last) { target = last; }
        if (target != _page) {
            _page = target;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var cap = Fonts.cap();
        var pages = pageCount();

        if (_page == 0) {
            _summary.draw(dc);
            if (pages > 1) {
                // More below: caption + a small down arrow.
                Ui.text(dc, 100, 171, cap, Palette.DIM, "SPLITS", Ui.CENTER);
                var ax = Ui.px(dc, 100);
                var ay = Ui.px(dc, 179.5);
                var s = Ui.px(dc, 3.5);
                dc.setColor(Palette.DIM, Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon([[ax - s, ay], [ax + s, ay], [ax, ay + s]] as Array<Graphics.Point2D>);
            }
            Ui.hint(dc, false, "DONE");
            return;
        }

        if (_page == 1) {
            _drawBreakdownPage(dc, pages);
            return;
        }

        var records = (engine as WorkoutEngine).records as Array;
        Ui.text(dc, 100, 27, cap, Palette.GOLD, "SPLITS", Ui.CENTER);
        var first = (_page - 2) * ROWS_PER_PAGE;
        for (var row = 0; row < ROWS_PER_PAGE; row += 1) {
            var idx = first + row;
            if (idx >= records.size()) { break; }
            _drawRow(dc, records, idx, 41 + row * 29, 29, row > 0);
        }
        Ui.text(dc, 100, 172, cap, Palette.DIM,
            _page.toString() + " / " + (pages - 1).toString(), Ui.CENTER);
    }

    private function _drawBreakdownPage(dc as Graphics.Dc, pages as Number) as Void {
        var cap = Fonts.cap();
        Ui.text(dc, 100, 27, cap, Palette.GOLD, "BREAKDOWN", Ui.CENTER);

        _drawBreakdownRow(dc, 41, 29, false, Palette.CYAN, "RUN",
            _summary.runMs, _summary.runTargetMs, true);
        _drawBreakdownRow(dc, 70, 29, true, Palette.CORAL, "ROX ZONE",
            _summary.roxMs, _summary.roxTargetMs, _summary.hasRox);
        _drawBreakdownRow(dc, 99, 29, true, Palette.GOLD, "STATION",
            _summary.stationMs, _summary.stationTargetMs, true);

        if (_summary.worstName != null) {
            var barColor = _summary.worstBehind ? Palette.CORAL : Palette.EMERALD;
            var actualWorst = _summary.worstTargetMs + _summary.worstDeltaMs;
            _drawBreakdownRow(dc, 128, 29, true, barColor,
                "SLOW " + (_summary.worstName as String),
                actualWorst, _summary.worstTargetMs, true);
        }

        Ui.text(dc, 100, 172, cap, Palette.DIM,
            "1 / " + (pages - 1).toString(), Ui.CENTER);
    }

    private function _drawBreakdownRow(
            dc as Graphics.Dc,
            top as Number,
            height as Number,
            divider as Boolean,
            barColor as Number,
            label as String,
            actualMs as Long,
            targetMs as Long,
            active as Boolean) as Void {
        var cap = Fonts.cap();
        var half = Ui.halfChord(97, 41);
        var left = 100 - half + 5;
        var right = 100 + half - 5;

        if (divider) { Ui.hairline(dc, top, left, right); }

        dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.px(dc, left), Ui.px(dc, top + 5), Ui.px(dc, 2.5), Ui.px(dc, height - 10));

        var textLeft = left + 7;
        var y1 = top + 9;
        var y2 = top + 21;
        Ui.text(dc, textLeft, y1, cap, Styles.COLOR_TEXT,
            Ui.fit(dc, label, cap, Ui.px(dc, right - textLeft - 38)), Ui.LEFT);
        if (!active) {
            Ui.text(dc, right, y1, cap, Palette.DIM, "--", Ui.RIGHT);
            Ui.text(dc, textLeft, y2, cap, Palette.DIM, "ROX OFF", Ui.LEFT);
            return;
        }
        Ui.text(dc, right, y1, cap, Styles.COLOR_TEXT, Styles.formatClock(actualMs), Ui.RIGHT);
        if (targetMs > 0l) {
            var deltaMs = actualMs - targetMs;
            Ui.text(dc, textLeft, y2, cap, Palette.DIM,
                "GOAL " + Styles.formatClock(targetMs), Ui.LEFT);
            Ui.text(dc, right, y2, cap, Styles.colorForDelta(deltaMs),
                Styles.formatDelta(deltaMs), Ui.RIGHT);
        }
    }

    private function _drawRow(
            dc as Graphics.Dc,
            records as Array,
            idx as Number,
            top as Number,
            height as Number,
            divider as Boolean) as Void {
        var rec = records[idx] as Dictionary;
        var type = rec[SegmentRecord.TYPE] as String;
        var cap = Fonts.cap();

        // One column for every row: as wide as the first row's top edge,
        // the narrowest point of the list on a round screen.
        var half = Ui.halfChord(97, 41);
        var left = 100 - half + 5;
        var right = 100 + half - 5;

        if (divider) { Ui.hairline(dc, top, left, right); }

        var barColor = Styles.colorForSegmentType(type);
        dc.setColor(barColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(Ui.px(dc, left), Ui.px(dc, top + 5), Ui.px(dc, 2.5), Ui.px(dc, height - 10));

        var textLeft = left + 7;
        var y1 = top + 9;
        var y2 = top + 21;
        var durMs = SegmentRecord.activeDurationMs(rec);
        Ui.text(dc, textLeft, y1, cap, Styles.COLOR_TEXT, _rowLabel(rec, records, idx), Ui.LEFT);
        Ui.text(dc, right, y1, cap, Styles.COLOR_TEXT, Styles.formatClock(durMs), Ui.RIGHT);

        var targets = _goal[GoalStore.TARGET_SEGMENTS_MS] as Array?;
        if (targets != null && idx < targets.size() && targets[idx] != null) {
            var targetMs = (targets[idx] as Number or Long).toLong();
            var deltaMs = durMs - targetMs;
            Ui.text(dc, textLeft, y2, cap, Palette.DIM,
                "GOAL " + Styles.formatClock(targetMs), Ui.LEFT);
            Ui.text(dc, right, y2, cap, Styles.colorForDelta(deltaMs),
                Styles.formatDelta(deltaMs), Ui.RIGHT);
        }
    }

    private function _rowLabel(rec as Dictionary, records as Array, idx as Number) as String {
        var type = rec[SegmentRecord.TYPE] as String;
        if (type.equals(SegmentType.STATION)) {
            var segs = ((engine as WorkoutEngine).template as Dictionary)[WorkoutTemplate.SEGMENTS] as Array<Dictionary>;
            var segIndex = rec[SegmentRecord.INDEX] as Number;
            if (segIndex >= 0 && segIndex < segs.size()) {
                var kind = (segs[segIndex] as Dictionary)[WorkoutSegment.STATION_KIND];
                if (kind != null) { return StationKind.shortName(kind as String); }
            }
            return "STATION";
        }
        if (type.equals(SegmentType.RUN)) {
            var runIdx = 0;
            for (var i = 0; i <= idx; i += 1) {
                var r = records[i] as Dictionary;
                if ((r[SegmentRecord.TYPE] as String).equals(SegmentType.RUN)) {
                    runIdx += 1;
                }
            }
            return "RUN " + runIdx.toString();
        }
        return "ROX ZONE";
    }
}

class ResultViewDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onNextPage() as Boolean {
        var view = WatchUi.getCurrentView()[0];
        if (view instanceof ResultView) {
            view.scrollBy(1);
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        var view = WatchUi.getCurrentView()[0];
        if (view instanceof ResultView) {
            view.scrollBy(-1);
        }
        return true;
    }

    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        var view = WatchUi.getCurrentView()[0];
        if (!(view instanceof ResultView)) { return true; }
        var dir = event.getDirection();
        if (dir == WatchUi.SWIPE_UP) {
            view.scrollBy(1);
        } else if (dir == WatchUi.SWIPE_DOWN) {
            view.scrollBy(-1);
        }
        return true;
    }

    function onBack() as Boolean {
        // Return to home (skip the ActiveWorkoutView that's been replaced).
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
