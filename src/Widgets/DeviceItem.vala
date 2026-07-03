/*
 * SPDX-License-Identifier: LGPL-2.0-or-later
 * SPDX-FileCopyrightText: 2021-2024 elementary, Inc. (https://elementary.io)
 *
 * Authored by: Sean Davis <sean@bluesabre.org>
 */

public class Sound.Widgets.DeviceItem : Gtk.ListBoxRow {
    public signal void activated ();

    public Sound.Device device { get; construct; }
    public Gtk.ListBoxRow? row { get; construct; }

    private bool is_priority;
    private Gtk.RadioButton radio_button;
    private Gtk.Label profile_label;

    public DeviceItem (Device device, Gtk.ListBoxRow? row) {
        Object (device: device, row: row);
    }

    class construct {
        set_css_name (Gtk.STYLE_CLASS_MENUITEM);
    }

    construct {
        var label = new Gtk.Label (device.display_name) {
            halign = START,
            hexpand = true,
            ellipsize = MIDDLE
        };

        var image = new Gtk.Image.from_icon_name (device.icon_name + "-symbolic", MENU) {
            use_fallback = true
        };

        profile_label = new Gtk.Label (null) {
            halign = START,
            hexpand = true,
            ellipsize = END,
            no_show_all = true,
            xalign = 0
        };
        profile_label.get_style_context ().add_class (Gtk.STYLE_CLASS_DIM_LABEL);
        profile_label.get_style_context ().add_class (Granite.STYLE_CLASS_SMALL_LABEL);

        var label_box = new Gtk.Box (VERTICAL, 0) {
            hexpand = true
        };
        label_box.add (label);
        label_box.add (profile_label);

        var box = new Gtk.Box (HORIZONTAL, 6);
        box.add (label_box);
        box.add (image);

        radio_button = new Gtk.RadioButton (null) {
            child = box,
            active = device.is_default,
            hexpand = true,
            xalign = 0
        };

        if (row != null) {
            var item = (DeviceItem) row;
            radio_button.set_group (item.radio_button.get_group ());
        }

        child = radio_button;

        show_all ();
        selectable = false;
        no_show_all = true;

        radio_button.toggled.connect (() => {
            if (radio_button.active) {
                activated ();
            }
            update_visible (radio_button.active);
        });

        device.notify["card-active-profile-name"].connect (update_profile_label);
        device.notify["icon-name"].connect (update_profile_label);
        device.notify["profiles"].connect (update_profile_label);

        is_priority = device.is_priority;
        update_profile_label ();
        update_visible (device.is_default);
    }

    public void set_default () {
        radio_button.active = true;
        is_priority = true;
        visible = true;
    }

    private void update_visible (bool is_default) {
        visible = is_priority || is_default;
    }

    private void update_profile_label () {
        var profile_summary = device.get_profile_summary ();
        if (profile_summary == null) {
            profile_label.visible = false;
            tooltip_text = device.display_name;
            radio_button.tooltip_text = device.display_name;
            profile_label.tooltip_text = null;
            return;
        }

        profile_label.label = profile_summary;
        profile_label.visible = true;

        var summary_tooltip = "%s\n%s".printf (
            Markup.escape_text (device.display_name),
            Granite.TOOLTIP_SECONDARY_TEXT_MARKUP.printf (Markup.escape_text (profile_summary))
        );
        tooltip_markup = summary_tooltip;
        radio_button.tooltip_markup = summary_tooltip;
        profile_label.tooltip_markup = summary_tooltip;
    }
}
