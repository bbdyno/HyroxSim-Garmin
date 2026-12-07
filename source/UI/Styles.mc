//
//  Styles.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 4/19/26.
//

import Toybox.Graphics;
import Toybox.Lang;

// 2.1 APEX CARBON design tokens — pure black + Volt Gold + semantic phases.
//
// Two palettes, picked at build time by monkey.jungle annotations:
//   :amoled — exact APEX CARBON colours (fr265, fr965, fenix847mm, vivoactive5).
//   :mip    — fenix 7's 64-colour panel only has 00/55/AA/FF per channel, so
//             every token is snapped to a high-contrast colour that panel shows
//             (and dark track greys are lifted so they do not render as black).
(:amoled)
module Palette {
    const GOLD     = 0xFFE01B;   // Volt Gold — brand accent & stations
    const CYAN     = 0x38BDF8;   // Electric Run Cyan — run phase
    const CORAL    = 0xFB923C;   // RoxZone Coral — rox zone & behind goal
    const EMERALD  = 0x34D399;   // Ahead Emerald — ahead of goal
    const ORANGE   = 0xFB923C;   // alias for behind goal
    const BLUE     = 0x38BDF8;   // alias for run phase
    const GREY     = 0x94A3B8;   // Slate — secondary text
    const DIM      = 0x64748B;   // Muted Slate — tertiary text
    const UPCOMING = 0x222736;   // Dark Track — unreached ring blocks
    const HAIRLINE = 0x222736;   // Dark Track — dividers
}

(:mip)
module Palette {
    const GOLD     = 0xFFFF00;
    const CYAN     = 0x00AAFF;
    const CORAL    = 0xFF5500;
    const EMERALD  = 0x55FF00;
    const ORANGE   = 0xFF5500;
    const BLUE     = 0x00AAFF;
    const GREY     = 0xAAAAAA;
    const DIM      = 0xAAAAAA;
    const UPCOMING = 0x555555;
    const HAIRLINE = 0x555555;
}

module Styles {
    const COLOR_BACKGROUND = 0x000000;   // pure black
    const COLOR_TEXT       = 0xFFFFFF;

    // Semantic phase colour for a segment type:
    //   RUN -> Electric Cyan, ROX_ZONE -> Coral Orange, STATION -> Volt Gold.
    function colorForSegmentType(type as String) as Number {
        if (type.equals(SegmentType.RUN))      { return Palette.CYAN; }
        if (type.equals(SegmentType.ROX_ZONE)) { return Palette.CORAL; }
        if (type.equals(SegmentType.STATION))  { return Palette.GOLD; }
        return COLOR_TEXT;
    }

    // Ahead of (or on) goal = Emerald, behind = Coral Orange.
    function colorForDelta(deltaMs as Long) as Number {
        return deltaMs > 0l ? Palette.CORAL : Palette.EMERALD;
    }

    // MARK: - Time formatting

    // "4:12", "12:34", "1:02:15" — no leading zero on the first field.
    function formatClock(ms as Long) as String {
        if (ms < 0l) { ms = 0l; }
        var totalSec = (ms / 1000l).toNumber();
        var h = totalSec / 3600;
        var m = (totalSec % 3600) / 60;
        var s = totalSec % 60;
        if (h > 0) {
            return h.toString() + ":" + m.format("%02d") + ":" + s.format("%02d");
        }
        return m.toString() + ":" + s.format("%02d");
    }

    // "+0:21" / "-0:12". Positive = over target (behind).
    function formatDelta(ms as Long) as String {
        if (ms > 0l) { return "+" + formatClock(ms); }
        return "-" + formatClock(-ms);
    }
}
