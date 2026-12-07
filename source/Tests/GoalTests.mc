//
//  GoalTests.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 12/7/26.
//

import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

// Verifies Season 8-9 HYROX benchmarks, on-wrist Goal Tier scaling,
// phone goal override priority, and ResultSummary Run/Rox/Station totals.
module GoalTests {

    (:test)
    function testSeason89BenchmarksAndTiers(logger as Logger) as Boolean {
        // Verified Season 8-9 benchmark totals (seconds)
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MEN_OPEN_SINGLE, PaceReference.TIER_MEDIAN),
            5269); // 1:27:49
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MEN_OPEN_SINGLE, PaceReference.TIER_TOP_25),
            4680); // 1:18:00
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MEN_OPEN_SINGLE, PaceReference.TIER_TOP_10),
            4211); // 1:10:11
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.WOMEN_OPEN_SINGLE, PaceReference.TIER_MEDIAN),
            5768); // 1:36:08
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.WOMEN_OPEN_SINGLE, PaceReference.TIER_TOP_10),
            4688); // 1:18:08
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MEN_PRO_SINGLE, PaceReference.TIER_MEDIAN),
            4850); // 1:20:50
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MEN_PRO_SINGLE, PaceReference.TIER_TOP_10),
            3950); // 1:05:50
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MIXED_DOUBLE, PaceReference.TIER_MEDIAN),
            4986); // 1:23:06
        Test.assertEqual(
            PaceReference.referenceTotalSecondsForTier(HyroxDivision.MIXED_DOUBLE, PaceReference.TIER_TOP_10),
            4106); // 1:08:26

        // Every division x tier produces a strictly positive total and top10 < top25 < seoul < median.
        var divs = HyroxDivision.all();
        for (var i = 0; i < divs.size(); i += 1) {
            var d = divs[i] as String;
            var t10 = PaceReference.referenceTotalSecondsForTier(d, PaceReference.TIER_TOP_10);
            var t25 = PaceReference.referenceTotalSecondsForTier(d, PaceReference.TIER_TOP_25);
            var seoul = PaceReference.referenceTotalSecondsForTier(d, PaceReference.TIER_SEOUL_AVG);
            var med = PaceReference.referenceTotalSecondsForTier(d, PaceReference.TIER_MEDIAN);
            Test.assert(t10 > 0);
            Test.assert(t10 < t25);
            Test.assert(t25 < seoul);
            Test.assert(seoul < med);
        }
        return true;
    }

    (:test)
    function testPresetTargetsSumAccuratelyFor31And16Segments(logger as Logger) as Boolean {
        var preset31 = WorkoutTemplate.hyroxPreset(HyroxDivision.MEN_OPEN_SINGLE);
        var targets31 = PaceReference.defaultTargetsForPreset(preset31, 5269);
        Test.assertEqual(targets31.size(), 31);
        var sum31 = 0;
        for (var i = 0; i < targets31.size(); i += 1) {
            Test.assert((targets31[i] as Number) > 0);
            sum31 += (targets31[i] as Number);
        }
        Test.assertEqual(sum31, 5269);

        // ROX OFF 16-segment preset
        var preset16 = WorkoutTemplate.hyroxPreset(HyroxDivision.MEN_OPEN_SINGLE);
        preset16[WorkoutTemplate.SEGMENTS] = WorkoutTemplate.logicalSegments(preset16);
        preset16[WorkoutTemplate.USES_ROX_ZONE] = false;
        var targets16 = PaceReference.defaultTargetsForPreset(preset16, 4211);
        Test.assertEqual(targets16.size(), 16);
        var sum16 = 0;
        for (var i = 0; i < targets16.size(); i += 1) {
            Test.assert((targets16[i] as Number) > 0);
            sum16 += (targets16[i] as Number);
        }
        Test.assertEqual(sum16, 4211);
        return true;
    }

    (:test)
    function testGoalStoreTierAndPhoneOverridePriority(logger as Logger) as Boolean {
        Application.Storage.clearValues();
        Test.assertEqual(GoalStore.getTier(), PaceReference.TIER_MEDIAN);

        var tpl = WorkoutTemplate.hyroxPreset(HyroxDivision.MEN_OPEN_SINGLE);
        GoalStore.setTier(PaceReference.TIER_TOP_10);
        Test.assertEqual(GoalStore.getTier(), PaceReference.TIER_TOP_10);

        var resolved = GoalStore.resolve(tpl);
        Test.assertEqual(resolved[GoalStore.TARGET_TOTAL_MS] as Long, 4211000l);
        Test.assertEqual((resolved[GoalStore.TARGET_SEGMENTS_MS] as Array).size(), 31);

        // Phone-pushed goal for matching division overrides the on-wrist tier.
        var segs = new Array<Long>[31];
        for (var i = 0; i < 31; i += 1) { segs[i] = 100000l; }
        GoalStore.save({
            GoalStore.DIVISION => HyroxDivision.MEN_OPEN_SINGLE,
            GoalStore.TEMPLATE_NAME => "Phone Custom",
            GoalStore.TARGET_TOTAL_MS => 3100000l,
            GoalStore.TARGET_SEGMENTS_MS => segs,
            GoalStore.RECEIVED_AT_MS => 12345l
        });
        var overridden = GoalStore.resolve(tpl);
        Test.assertEqual(overridden[GoalStore.TARGET_TOTAL_MS] as Long, 3100000l);

        // Custom template (division == null) must not crash when a division goal is stored.
        var customTpl = WorkoutTemplate.make(
            "Custom", null, [WorkoutSegment.run(1000)], false, false);
        var customResolved = GoalStore.resolve(customTpl);
        Test.assertEqual(customResolved[GoalStore.TARGET_TOTAL_MS] as Long, 3840000l);

        Application.Storage.clearValues();
        return true;
    }

    (:test)
    function testResultSummaryAggregatesRunRoxStation(logger as Logger) as Boolean {
        Application.Storage.clearValues();
        GoalStore.setTier(PaceReference.TIER_MEDIAN);
        var tpl = WorkoutTemplate.hyroxPreset(HyroxDivision.MEN_OPEN_SINGLE);
        var goal = GoalStore.resolve(tpl);
        var eng = new WorkoutEngine(tpl);
        var t = 0l;
        eng.start(t);
        var segs = tpl[WorkoutTemplate.SEGMENTS] as Array<Dictionary>;
        for (var i = 0; i < segs.size(); i += 1) {
            var type = (segs[i] as Dictionary)[WorkoutSegment.TYPE] as String;
            if (type.equals(SegmentType.RUN))           { t += 300000l; }
            else if (type.equals(SegmentType.ROX_ZONE)) { t += 20000l; }
            else                                        { t += 240000l; }
            eng.advance(t);
        }

        var summary = new ResultSummary(eng, goal);
        Test.assert(summary.complete);
        Test.assert(summary.hasRox);
        Test.assertEqual(summary.runMs, 8l * 300000l);
        Test.assertEqual(summary.roxMs, 15l * 20000l);
        Test.assertEqual(summary.stationMs, 8l * 240000l);
        Test.assertEqual(summary.totalMs, summary.runMs + summary.roxMs + summary.stationMs);
        Application.Storage.clearValues();
        return true;
    }
}
