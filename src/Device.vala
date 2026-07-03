// -*- Mode: vala; indent-tabs-mode: nil; tab-width: 4 -*-
/*-
 * Copyright 2021 elementary, Inc. (https://elementary.io)
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public
 * License along with this library; if not, write to the
 * Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301 USA.
 *
 * Authored by: Sean Davis <sean@bluesabre.org>
 */

public class Sound.Device : GLib.Object {
    public class Port {
        public string name;
        public string description;
        public uint32 priority;
    }

    public signal void removed ();
    public signal void defaulted ();

    // info from card and ports
    public PulseAudio.Direction direction { get; set; default = INPUT; }
    public string id { get; construct; }
    public uint32 card_index { get; construct; }
    public string port_name { get; construct; }
    public string display_name { get; set; }
    public string form_factor { get; set; }
    public string icon_name { get; set; }
    public Gee.ArrayList<string> profiles { get; set; }
    public string card_active_profile_name { get; set; }

    // sink info
    public string? sink_name { get; set; }
    public int sink_index { get; set; }
    public string? card_sink_name { get; set; }
    public string? card_sink_port_name { get; set; }
    public int card_sink_index { get; set; }

    // source info
    public string? source_name { get; set; }
    public int source_index { get; set; }
    public string? card_source_name { get; set; }
    public string? card_source_port_name { get; set; }
    public int card_source_index { get; set; }

    // info from source or sink
    public bool is_default { get; set; default = false; }
    public bool is_priority { get; set; default = false; }

    public Device (string id, uint32 card_index, string port_name) {
        Object (id: id, card_index: card_index, port_name: port_name);
    }

    construct {
        profiles = new Gee.ArrayList<string> ();
    }

    public string? get_matching_profile (Device? other_device) {
        if (other_device != null) {
            foreach (var profile in profiles) {
                if (other_device.profiles.contains (profile)) {
                    return profile;
                }
            }
        }

        return null;
    }

    public bool is_bluetooth_audio () {
        var device_id = id.down ();
        return device_id.contains ("bluez") ||
            (icon_name != null && icon_name.contains ("bluetooth")) ||
            has_bluetooth_profile ();
    }

    public bool is_low_quality_call_profile () {
        if (!is_bluetooth_audio () || card_active_profile_name == null) {
            return false;
        }

        var profile = card_active_profile_name.down ();
        return profile.contains ("headset") ||
            profile.contains ("handsfree") ||
            profile.contains ("hsp") ||
            profile.contains ("hfp");
    }

    public string? get_profile_summary () {
        if (!is_bluetooth_audio ()) {
            return null;
        }

        if (is_low_quality_call_profile ()) {
            return _("Call mode: microphone on, lower audio quality");
        }

        if (card_active_profile_name != null) {
            var profile = card_active_profile_name.down ();
            if (profile.contains ("a2dp")) {
                return _("High quality Bluetooth audio");
            }
        }

        return _("Bluetooth audio");
    }

    private bool has_bluetooth_profile () {
        foreach (var profile in profiles) {
            var lowered = profile.down ();
            if (lowered.contains ("a2dp") ||
                lowered.contains ("headset") ||
                lowered.contains ("handsfree") ||
                lowered.contains ("hsp") ||
                lowered.contains ("hfp")) {
                return true;
            }
        }

        return false;
    }
}
