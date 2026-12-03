#pragma once

/// @file Log.h
/// @brief Diagnostic logging driver interface, the same for every target.
///
/// This header only declares @ref drivers::logMessage. Each target links exactly
/// one implementation:
///
/// | Target   | Implementation                                        |
/// |----------|-------------------------------------------------------|
/// | Emulator | @c Firmware/Emulation/EmulatorLog.cpp (SDL_Log)       |
/// | Firmware | @c Firmware/Loop/HardwareLog.cpp (stub for now)       |
///
/// Code logs through @ref LOG. In release builds (@c NDEBUG) it expands to nothing.

namespace drivers
{

/// @brief Emit one printf-style diagnostic line.
void logMessage(const char* fmt, ...) __attribute__((format(printf, 1, 2)));

} // namespace drivers

#ifdef NDEBUG
#  define LOG(...) do {} while (0)
#else
#  define LOG(...) ::drivers::logMessage(__VA_ARGS__)
#endif
