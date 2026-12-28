#!/bin/sh
# Waypoint: sessions that are not Waypoint's. Some projects also run an
# automated agent in a checkout of the same repository, with instructions of
# its own. The project lists paths in .waypoint/skip-when, one per line,
# relative to its root; blank lines and lines starting with # are ignored.
# When any listed path exists, every Waypoint hook steps aside. This is a
# switch for a cooperating agent, not a security boundary.
# Sourced by the hooks, and by the installer to compose the rule line.
# Installed by the Waypoint installer beside each adapter's hooks.

# waypoint_skip_paths prints the paths listed in <root>/.waypoint/skip-when.
waypoint_skip_paths() {
	_wp_list="$1/.waypoint/skip-when"
	[ -f "$_wp_list" ] || return 0
	sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^#/d' -e '/^$/d' "$_wp_list"
}

# waypoint_skip succeeds when a path listed for <root> exists.
waypoint_skip() {
	_wp_root="$1"
	_wp_paths="$(waypoint_skip_paths "$_wp_root")"
	[ -n "$_wp_paths" ] || return 1
	while IFS= read -r _wp_path; do
		[ -e "$_wp_root/$_wp_path" ] && return 0
	done <<EOF
$_wp_paths
EOF
	return 1
}
