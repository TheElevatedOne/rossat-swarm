// Private definitions shared by the librossat translation units.
#pragma once

#include "rossat/rossat.h"

#include <hidapi/hidapi.h>

#include <string>

struct rossat_device {
    hid_device *hid = nullptr;
    rossat_device_info info{};
    // Per-device lock file: serialises multi-step exchanges (select + read,
    // write + status wait) between handles, threads and processes.
    int lock_fd = -1;
    int lock_depth = 0;
};

namespace rossat_internal {

// $XDG_RUNTIME_DIR/<name>, or a per-user name in /tmp without a runtime dir.
std::string runtime_path(const std::string &name);
// Lock file of the single lighting engine. Its mtime doubles as a "settings
// changed" stamp: writers touch it, a running engine reloads the profile.
std::string engine_lock_path();
void notify_engine();

} // namespace rossat_internal
