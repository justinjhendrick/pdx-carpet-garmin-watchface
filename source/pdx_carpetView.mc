import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

const color_carpet_teal =   0xFF00FFAA;
const color_carpet_blue =   0xFF000055;
const color_carpet_red =    0xFFFF0000;
const color_carpet_pink =   0xFFFF55AA;
const color_carpet_purple = 0xFFAA00FF;
const color_text_bg =       0xFFFFFFFF;
const color_text_fg =       0xFF000000;

const block_size = 6;
const blocks_per_cross = 11; // needs to be odd

class GSize {
    public var w;
    public var h;
    public function initialize(ww as Number, hh as Number) {
        self.w = ww;
        self.h = hh;
    }
}

class GPoint {
    public var x;
    public var y;
    public function initialize(xx as Number, yy as Number) {
        self.x = xx;
        self.y = yy;
    }
}

class GRect {
    public var origin;
    public var size;
    public function initialize(x as Number, y as Number, w as Number, h as Number) {
        self.origin = new GPoint(x, y);
        self.size = new GSize(w, h);
    }
}

class pdx_carpetView extends WatchUi.WatchFace {

    function grect_inset(bbox as GRect, border as Numeric) as GRect {
        return new GRect(
            bbox.origin.x + border,
            bbox.origin.y + border,
            bbox.size.w - 2 * border,
            bbox.size.h - 2 * border
        );
    }

    function fill_rect(dc as Dc, origin as GPoint, bbox as GRect, col as Numeric) as Void {
        dc.setFill(col);
        bbox.origin.x += origin.x;
        bbox.origin.y += origin.y;
        dc.fillRectangle(
            bbox.origin.x,
            bbox.origin.y,
            bbox.size.w,
            bbox.size.h
        );
    }

    function one_pdx(dc as Dc, bbox as GRect) as Void {
        var b = block_size;
        var g = 1;
        var s = b - 2 * g;
        // far left dot
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                0,
                5 * b + g,
                s,
                s
            ),
            color_carpet_blue
        );
        // left bar
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                1 * b,
                5 * b + g,
                3 * b + s + g,
                s
            ),
            color_carpet_blue
        );
        // right bar
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                6 * b + g,
                5 * b + g,
                2 * b + s,
                s
            ),
            color_carpet_blue
        );
        // down bar
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                5 * b + g,
                6 * b + g,
                s,
                4 * b + s
            ),
            color_carpet_blue
        );
        // center
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                5 * b + g,
                5 * b + g,
                s,
                s
            ),
            color_carpet_blue
        );
        // red above center
        self.fill_rect(
            dc,
            bbox.origin,
            new GRect(
                5 * b + g,
                4 * b + g,
                s,
                s
            ),
            color_carpet_red
        );
        // downright dotted blue
        for (var i = 0; i < 2; i++) {
            var x = (6 + i) * b;
            self.fill_rect(
                dc,
                bbox.origin,
                new GRect(
                    x + g,
                    x + g,
                    s,
                    s
                ),
                color_carpet_blue
            );
        }
        // downleft dotted blue
        for (var i = 0; i < 3; i++) {
            var x = i * b;
            var y = 10 * b - x;
            self.fill_rect(
                dc,
                bbox.origin,
                new GRect(
                    x + g,
                    y + g,
                    s,
                    s
                ),
                color_carpet_blue
            );
        }
        // right purple dotted
        for (var x = 9 * b; x < 11 * b; x += b) {
            self.fill_rect(
                dc,
                bbox.origin,
                new GRect(
                    x + g,
                    5 * b + g,
                    s,
                    s
                ),
                color_carpet_purple
            );
        }
        // up pink dotted
        for (var y = 0; y < 5 * b; y += b) {
            self.fill_rect(
                dc,
                bbox.origin,
                new GRect(
                    4 * b + g,
                    y + g,
                    s,
                    s
                ),
                color_carpet_pink
            );
        }
        // down red dotted
        for (var y = 9 * b; y < 11 * b; y += b) {
            self.fill_rect(
                dc,
                bbox.origin,
                new GRect(
                    6 * b + g,
                    y + g,
                    s,
                    s
                ),
                color_carpet_red
            );
        }
    }

    function many_pdx(dc as Dc, bbox as GRect) as Void {
        dc.setFill(color_carpet_teal);
        dc.clear();
        var border = 4;
        var cross_size = border + block_size * blocks_per_cross + border;
        var i = 0;
        for (var y = bbox.origin.y - 2 * cross_size; y < bbox.size.h; y += cross_size) {
            var j = 0;
            for (var x = bbox.origin.x - 2 * cross_size; x < bbox.size.w; x += cross_size) {
                self.one_pdx(
                    dc,
                    self.grect_inset(
                        new GRect(
                            x + i * cross_size * 3 / 8,
                            y + j * cross_size * 3 / 8,
                            cross_size,
                            cross_size
                        ),
                        border
                    )
                );
                j++;
            }
            i++;
        }
    }

    function draw_digits(dc as Dc, vals as String, bbox as GRect, gap as Numeric, font as Graphics.FontType) {
        var y = bbox.origin.y;
        var h = bbox.size.h;
        var len = vals.length();
        var char_width = (bbox.size.w - (len + 1) * gap) / len;
        for (var i = 0; i < len; i++) {
            var x = gap + bbox.origin.x + (char_width + gap) * i;
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            System.println("" + x + ", " + y + ", " + char_width + ", " + h);
            dc.fillRoundedRectangle(x, y, char_width, h, 20);
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                x + char_width / 2,
                y + h / 2 + 2,
                font,
                vals.substring(i, i + 1),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );
        }
    }

    function onUpdate(dc as Dc) as Void {
        var bounds = new GRect(0, 0, dc.getWidth(), dc.getHeight());
        self.many_pdx(dc, bounds);
        var font = Graphics.FONT_SYSTEM_NUMBER_THAI_HOT;
        var now = System.getClockTime();
        var inset = grect_inset(bounds, 5);
        var sz = new GSize(inset.size.w / 2, Graphics.getFontHeight(font) * 13 / 16);
        var vertical_space = inset.size.h - sz.h;
        self.draw_digits(
            dc,
            now.hour.format("%02d"),
            new GRect(
                inset.origin.x,
                inset.origin.y + vertical_space / 2,
                sz.w,
                sz.h
            ),
            10,
            font
        );
        self.draw_digits(
            dc,
            now.min.format("%02d"),
            new GRect(
                inset.origin.x + sz.w,
                inset.origin.y + vertical_space / 2,
                sz.w,
                sz.h
            ),
            10,
            font
        );
    }

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {}
    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {}
    function onExitSleep() as Void {}
    function onEnterSleep() as Void {}
}
