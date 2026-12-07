//
//  PaceReference.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 4/19/26.
//

import Toybox.Lang;

// Season 8–9 (2025–2026) division-specific HYROX benchmark totals (seconds)
// and station-weighted split allocation used when the phone has not pushed
// an explicit goal.
//
// Source of truth for the full curve lives in iOS `PaceReference.swift`.
// Here we store compact per-division tier totals to keep RAM usage tiny.
module PaceReference {
    const TIER_MEDIAN    = "median";
    const TIER_TOP_25    = "top25";
    const TIER_TOP_10    = "top10";
    const TIER_SEOUL_AVG = "seoul";

    function allTiers() as Array<String> {
        return [TIER_MEDIAN, TIER_TOP_25, TIER_TOP_10, TIER_SEOUL_AVG];
    }

    function isValidTier(tier as String?) as Boolean {
        if (tier == null) { return false; }
        return tier.equals(TIER_MEDIAN)
            || tier.equals(TIER_TOP_25)
            || tier.equals(TIER_TOP_10)
            || tier.equals(TIER_SEOUL_AVG);
    }

    function tierLabel(tier as String) as String {
        if (tier.equals(TIER_TOP_10))    { return "TOP 10%"; }
        if (tier.equals(TIER_TOP_25))    { return "TOP 25%"; }
        if (tier.equals(TIER_SEOUL_AVG)) { return "SEOUL AVG"; }
        return "MEDIAN";
    }

    function tierShortLabel(tier as String) as String {
        if (tier.equals(TIER_TOP_10))    { return "T10"; }
        if (tier.equals(TIER_TOP_25))    { return "T25"; }
        if (tier.equals(TIER_SEOUL_AVG)) { return "SEOUL"; }
        return "MED";
    }

    function tierDescription(tier as String) as String {
        if (tier.equals(TIER_TOP_10))    { return "PODIUM PACE · SEASON 8-9"; }
        if (tier.equals(TIER_TOP_25))    { return "COMPETITIVE · SEASON 8-9"; }
        if (tier.equals(TIER_SEOUL_AVG)) { return "HYROX SEOUL BENCHMARK"; }
        return "DEFAULT · SEASON 8-9";
    }

    // Reference total seconds for the currently selected on-wrist goal tier.
    function referenceTotalSeconds(division as String?) as Number {
        return referenceTotalSecondsForTier(division, GoalStore.getTier());
    }

    // Season 8–9 (2025–2026) reference total seconds per division and tier.
    function referenceTotalSecondsForTier(division as String?, tier as String?) as Number {
        var t = isValidTier(tier) ? (tier as String) : TIER_MEDIAN;

        // 커스텀 템플릿은 디비전이 없다. null 에 .equals 를 부르면 시작과 동시에 죽는다.
        if (division == null) {
            if (t.equals(TIER_TOP_10))    { return 3840; }  // 1:04:00
            if (t.equals(TIER_TOP_25))    { return 4320; }  // 1:12:00
            if (t.equals(TIER_SEOUL_AVG)) { return 4680; }  // 1:18:00
            return 4800;                                    // 1:20:00
        }
        if (division.equals(HyroxDivision.MEN_OPEN_SINGLE)) {
            if (t.equals(TIER_TOP_10))    { return 4211; }  // 1:10:11
            if (t.equals(TIER_TOP_25))    { return 4680; }  // 1:18:00
            if (t.equals(TIER_SEOUL_AVG)) { return 5130; }  // 1:25:30
            return 5269;                                    // 1:27:49
        }
        if (division.equals(HyroxDivision.MEN_OPEN_DOUBLE)) {
            if (t.equals(TIER_TOP_10))    { return 3645; }  // 1:00:45
            if (t.equals(TIER_TOP_25))    { return 4035; }  // 1:07:15
            if (t.equals(TIER_SEOUL_AVG)) { return 4410; }  // 1:13:30
            return 4530;                                    // 1:15:30
        }
        if (division.equals(HyroxDivision.MEN_PRO_SINGLE)) {
            if (t.equals(TIER_TOP_10))    { return 3950; }  // 1:05:50
            if (t.equals(TIER_TOP_25))    { return 4335; }  // 1:12:15
            if (t.equals(TIER_SEOUL_AVG)) { return 4725; }  // 1:18:45
            return 4850;                                    // 1:20:50
        }
        if (division.equals(HyroxDivision.MEN_PRO_DOUBLE)) {
            if (t.equals(TIER_TOP_10))    { return 3405; }  // 0:56:45
            if (t.equals(TIER_TOP_25))    { return 3750; }  // 1:02:30
            if (t.equals(TIER_SEOUL_AVG)) { return 4095; }  // 1:08:15
            return 4200;                                    // 1:10:00
        }
        if (division.equals(HyroxDivision.WOMEN_OPEN_SINGLE)) {
            if (t.equals(TIER_TOP_10))    { return 4688; }  // 1:18:08
            if (t.equals(TIER_TOP_25))    { return 5160; }  // 1:26:00
            if (t.equals(TIER_SEOUL_AVG)) { return 5625; }  // 1:33:45
            return 5768;                                    // 1:36:08
        }
        if (division.equals(HyroxDivision.WOMEN_OPEN_DOUBLE)) {
            if (t.equals(TIER_TOP_10))    { return 4160; }  // 1:09:20
            if (t.equals(TIER_TOP_25))    { return 4575; }  // 1:16:15
            if (t.equals(TIER_SEOUL_AVG)) { return 4980; }  // 1:23:00
            return 5110;                                    // 1:25:10
        }
        if (division.equals(HyroxDivision.WOMEN_PRO_SINGLE)) {
            if (t.equals(TIER_TOP_10))    { return 4380; }  // 1:13:00
            if (t.equals(TIER_TOP_25))    { return 4820; }  // 1:20:20
            if (t.equals(TIER_SEOUL_AVG)) { return 5240; }  // 1:27:20
            return 5380;                                    // 1:29:40
        }
        if (division.equals(HyroxDivision.WOMEN_PRO_DOUBLE)) {
            if (t.equals(TIER_TOP_10))    { return 3885; }  // 1:04:45
            if (t.equals(TIER_TOP_25))    { return 4275; }  // 1:11:15
            if (t.equals(TIER_SEOUL_AVG)) { return 4650; }  // 1:17:30
            return 4770;                                    // 1:19:30
        }
        if (division.equals(HyroxDivision.MIXED_DOUBLE)) {
            if (t.equals(TIER_TOP_10))    { return 4106; }  // 1:08:26
            if (t.equals(TIER_TOP_25))    { return 4485; }  // 1:14:45
            if (t.equals(TIER_SEOUL_AVG)) { return 4860; }  // 1:21:00
            return 4986;                                    // 1:23:06
        }
        return 5269;
    }

    // Default per-segment duration bucket used when only a type and total
    // goal are available. Rough proportional split:
    //   run: 47%, station: 46%, rox zone: 7%
    function defaultSegmentSeconds(type as String, totalSeconds as Number) as Number {
        if (type.equals(SegmentType.RUN)) {
            return ((totalSeconds * 47) / 100 / 8).toNumber();
        }
        if (type.equals(SegmentType.STATION)) {
            return ((totalSeconds * 46) / 100 / 8).toNumber();
        }
        return ((totalSeconds * 7) / 100 / 15).toNumber();
    }

    // Relative time weight for each segment (calibrated to Season 8-9 splits:
    // 8 x 312 = 2496s run, 15 x 25 = 375s rox, 2394s across 8 stations).
    function _segmentWeight(seg as Dictionary) as Number {
        var type = seg[WorkoutSegment.TYPE] as String;
        if (type.equals(SegmentType.RUN))      { return 312; }
        if (type.equals(SegmentType.ROX_ZONE)) { return 25; }
        var kind = seg[WorkoutSegment.STATION_KIND];
        if (kind == null) { return 300; }
        var k = kind as String;
        if (k.equals(StationKind.SKI_ERG))            { return 270; }
        if (k.equals(StationKind.SLED_PUSH))          { return 211; }
        if (k.equals(StationKind.SLED_PULL))          { return 299; }
        if (k.equals(StationKind.BURPEE_BROAD_JUMPS)) { return 345; }
        if (k.equals(StationKind.ROWING))             { return 285; }
        if (k.equals(StationKind.FARMERS_CARRY))      { return 165; }
        if (k.equals(StationKind.SANDBAG_LUNGES))     { return 330; }
        if (k.equals(StationKind.WALL_BALLS))         { return 489; }
        return 300;
    }

    // Build a segment target array aligned with any HYROX preset (31 or 16
    // segments) or custom template, summing cleanly to `totalSeconds`.
    function defaultTargetsForPreset(
            template as Dictionary,
            totalSecondsOverride as Number?) as Array<Number> {
        var division = template[WorkoutTemplate.DIVISION] as String?;
        var total = totalSecondsOverride != null
            ? (totalSecondsOverride as Number)
            : referenceTotalSeconds(division);

        var segs = template[WorkoutTemplate.SEGMENTS] as Array<Dictionary>;
        var n = segs.size();
        if (n == 0) { return [] as Array<Number>; }

        var weights = new Array<Number>[n];
        var sumW = 0;
        for (var i = 0; i < n; i += 1) {
            var w = _segmentWeight(segs[i] as Dictionary);
            weights[i] = w;
            sumW += w;
        }

        var out = new Array<Number>[n];
        var allocated = 0;
        for (var i = 0; i < n; i += 1) {
            var sec = ((total.toLong() * (weights[i] as Number).toLong()) / sumW.toLong()).toNumber();
            if (sec < 1) { sec = 1; }
            out[i] = sec;
            allocated += sec;
        }

        // Adjust rounding remainder so sum(out) == total exactly.
        var diff = total - allocated;
        var cursor = 0;
        while (diff != 0 && cursor < n * 4) {
            var idx = cursor % n;
            var t = (segs[idx] as Dictionary)[WorkoutSegment.TYPE] as String;
            if (!t.equals(SegmentType.ROX_ZONE) || cursor >= n) {
                if (diff > 0) {
                    out[idx] = (out[idx] as Number) + 1;
                    diff -= 1;
                } else if ((out[idx] as Number) > 1) {
                    out[idx] = (out[idx] as Number) - 1;
                    diff += 1;
                }
            }
            cursor += 1;
        }
        return out;
    }
}
