//
//  WheelView.mc
//  HyroxSimGarmin
//
//  Created by bbdyno on 10/12/26.
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Flat list used by every menu-like screen (home, division, ROX zone,
// workout actions, my workouts). The focused row sits in the middle between
// two hairlines with a gold bar; the rows above and below peek in grey.
//
//        DIVISION            header (gold caption)
//      MEN OPEN              previous row
//   ───────────────────
//   ▌ MEN PRO                focused row: title
//   ▌ SINGLES · REF 1:10:00               subtitle
//   ───────────────────
//      WOMEN OPEN            next row
//          3 / 9
//
// Rows are Dictionaries: { :id, :title, :sub, :peek (optional) }. Titles that the baked fonts
// cannot draw (user text) fall back to a system font automatically.
//
// Subclasses override activate() and back().
class WheelView extends WatchUi.View {

    public var header as String;
    public var header2 as String?;          // optional second header line
    public var header2Color as Number;
    public var items as Array<Dictionary>;
    public var selected as Number;
    public var hintLabel as String?;        // upper-right button hint
    public var showRing as Boolean;         // brand ring on the bezel (home)
    public var emptyTitle as String;
    public var emptySub as String;

    function initialize(headerText as String) {
        View.initialize();
        header = headerText;
        header2 = null;
        header2Color = Palette.GREY;
        items = [] as Array<Dictionary>;
        selected = 0;
        hintLabel = "OK";
        showRing = false;
        emptyTitle = "";
        emptySub = "";
    }

    // MARK: - Selection

    function setItems(list as Array<Dictionary>) as Void {
        items = list;
        if (selected >= items.size()) {
            selected = items.size() > 0 ? items.size() - 1 : 0;
        }
    }

    function selectedId() as String? {
        if (items.size() == 0) { return null; }
        return (items[selected] as Dictionary)[:id] as String;
    }

    function selectNext() as Void {
        if (selected < items.size() - 1) {
            selected += 1;
            WatchUi.requestUpdate();
        }
    }

    function selectPrev() as Void {
        if (selected > 0) {
            selected -= 1;
            WatchUi.requestUpdate();
        }
    }

    // Called on SELECT / tap on the focused row.
    function activate() as Void {
    }

    // Called on BACK. Return false to let the system pop the view.
    function back() as Boolean {
        return false;
    }

    // Which row a touch at pixel y landed on: -1 previous, 0 focused, 1 next.
    function rowAt(y as Number, height as Number) as Number {
        if (y < height * 72 / 200) { return -1; }
        if (y > height * 128 / 200) { return 1; }
        return 0;
    }

    // MARK: - Drawing

    function onUpdate(dc as Graphics.Dc) as Void {
        Ui.clear(dc);
        var cap = Fonts.cap();
        if (showRing) {
            Ring.draw(dc, null, 16, Palette.GOLD);
        } else {
            // Subtle top bezel accent arc (70°..110°).
            var arcPen = dc.getWidth() >= 360 ? 3 : 2;
            dc.setColor(Palette.GOLD, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(arcPen);
            dc.drawArc(dc.getWidth() / 2, dc.getHeight() / 2,
                Ui.px(dc, 96), Graphics.ARC_COUNTER_CLOCKWISE, 70, 110);
            dc.setPenWidth(1);
        }

        Ui.text(dc, 100, 22, cap, Palette.GOLD, header, Ui.CENTER);
        if (header2 != null) {
            var h2Bg = _pillBgForColor(header2Color);
            var h2Border = h2Bg == Palette.SURFACE_PILL ? Palette.BORDER_DIM : header2Color;
            Ui.pill(dc, 100, 38, 4, 11.5, h2Bg, h2Border, header2Color, cap, header2 as String);
        }

        var cardX = Ui.px(dc, 18);
        var cardY = Ui.px(dc, 73);
        var cardW = Ui.px(dc, 164);
        var cardH = Ui.px(dc, 54);
        var cardR = Ui.px(dc, 12);

        var n = items.size();
        if (n == 0) {
            dc.setColor(Palette.SURFACE, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cardX, cardY, cardW, cardH, cardR);
            dc.setColor(Palette.BORDER_CARD, Graphics.COLOR_TRANSPARENT);
            dc.drawRoundedRectangle(cardX, cardY, cardW, cardH, cardR);
            Ui.text(dc, 100, 92, Fonts.title(), Styles.COLOR_TEXT, emptyTitle, Ui.CENTER);
            Ui.text(dc, 100, 111, cap, Palette.GREY, emptySub, Ui.CENTER);
            return;
        }

        // Focused rounded focus card.
        dc.setColor(Palette.SURFACE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cardX, cardY, cardW, cardH, cardR);
        dc.setColor(Palette.BORDER_CARD, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(cardX, cardY, cardW, cardH, cardR);

        var x = 27;
        var maxTextW = Ui.px(dc, (hintLabel != null ? 158 : 172) - x);
        var item = items[selected] as Dictionary;
        var sub = item[:sub];
        var titleY = sub != null ? 91 : 100;
        _drawTitle(dc, item[:title] as String, x, titleY, maxTextW);
        if (sub != null) {
            Ui.text(dc, x, 111, cap, Palette.GREY,
                Ui.fit(dc, sub as String, cap, maxTextW), Ui.LEFT);
        }

        // Crisp right chevron inside the focused card when actionable.
        if (hintLabel != null) {
            var chevX = Ui.px(dc, 169);
            var chevY = Ui.px(dc, 100);
            var cw = Ui.px(dc, 2.5);
            var ch = Ui.px(dc, 4.5);
            dc.setColor(Palette.GOLD, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(dc.getWidth() >= 360 ? 3 : 2);
            dc.drawLine(chevX - cw, chevY - ch, chevX + cw, chevY);
            dc.drawLine(chevX + cw, chevY, chevX - cw, chevY + ch);
            dc.setPenWidth(1);
        }

        // Button hint sits at y = 56; keep previous peek row clear of it.
        var peekRight = Ui.px(dc, 166);
        if (hintLabel != null) {
            peekRight = Ui.hint(dc, true, hintLabel as String) - Ui.px(dc, 4);
        }
        if (selected > 0) {
            _drawPeek(dc, items[selected - 1] as Dictionary,
                x, 56, peekRight - Ui.px(dc, x));
        }
        if (selected < n - 1) {
            _drawPeek(dc, items[selected + 1] as Dictionary,
                x, 144, Ui.px(dc, 166 - x));
        }
        if (n > 1) {
            Ui.pill(dc, 100, 172, 4, 11, Palette.SURFACE_PILL, Palette.BORDER_DIM,
                Palette.GREY, cap, (selected + 1).toString() + " / " + n.toString());
        }
    }

    private function _pillBgForColor(c as Number) as Number {
        if (c == Palette.EMERALD) { return Palette.PILL_EMERALD_BG; }
        if (c == Palette.CORAL)   { return Palette.PILL_CORAL_BG; }
        if (c == Palette.CYAN)    { return Palette.PILL_CYAN_BG; }
        if (c == Palette.GOLD)    { return Palette.PILL_GOLD_BG; }
        return Palette.SURFACE_PILL;
    }

    private function _drawTitle(
            dc as Graphics.Dc,
            title as String,
            xUnits as Number,
            yUnits as Number,
            maxWidth as Number) as Void {
        var font = Ui.isPlain(title) ? Fonts.title() : Graphics.FONT_SMALL;
        Ui.text(dc, xUnits, yUnits, font, Styles.COLOR_TEXT,
            Ui.fit(dc, title, font, maxWidth), Ui.LEFT);
    }

    // Neighbour rows show :peek (a longer, unambiguous label) when the row
    // has one and it fits, else the title.
    private function _drawPeek(
            dc as Graphics.Dc,
            item as Dictionary,
            xUnits as Number,
            yUnits as Number,
            maxWidth as Number) as Void {
        var title = item[:title] as String;
        var peek = item[:peek];
        if (peek != null
                && dc.getTextWidthInPixels(peek as String, Fonts.cap()) <= maxWidth) {
            title = peek as String;
        }
        var font = Ui.isPlain(title) ? Fonts.cap() : Graphics.FONT_XTINY;
        Ui.text(dc, xUnits, yUnits, font, Palette.DIM,
            Ui.fit(dc, title, font, maxWidth), Ui.LEFT);
    }
}

// Input for any WheelView: UP/DOWN or swipe moves the focus, SELECT or a
// tap on the focused row activates it, a tap on a neighbour scrolls to it.
class WheelDelegate extends WatchUi.BehaviorDelegate {

    private var _view as WheelView;

    function initialize(view as WheelView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onSelect() as Boolean {
        _view.activate();
        return true;
    }

    function onNextPage() as Boolean {
        _view.selectNext();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.selectPrev();
        return true;
    }

    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        var dir = event.getDirection();
        if (dir == WatchUi.SWIPE_UP) {
            _view.selectNext();
            return true;
        }
        if (dir == WatchUi.SWIPE_DOWN) {
            _view.selectPrev();
            return true;
        }
        // Left/right fall through (swipe right = BACK on touch watches).
        return false;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var row = _view.rowAt(event.getCoordinates()[1],
            System.getDeviceSettings().screenHeight);
        if (row < 0) {
            _view.selectPrev();
        } else if (row > 0) {
            _view.selectNext();
        } else {
            _view.activate();
        }
        return true;
    }

    function onBack() as Boolean {
        return _view.back();
    }
}
