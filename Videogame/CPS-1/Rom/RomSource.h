#pragma once
#include "RomDefs.h"
#include <concepts>
#include <span>

namespace cps1
{

/**
 * @brief Contract every ROM-source backend satisfies, checked at the point of use.
 *
 * - @c scan() discovers the available games; call it once before the others.
 * - @c availableGames() returns a non-owning span, valid until the next @c scan().
 * - @c readRom(game, entry, dest) reads @c entry.size bytes into @c dest and
 *   returns @c false if the file cannot be read or @c dest is too small.
 *
 * Backends: @c FilesystemRomSource (host), SD/QSPI sources (Portenta, planned).
 *
 * @tparam T The candidate backend type.
 */
template<typename T>
concept RomSource = requires(T&                    src,
                             const T&              csrc,
                             const GameDescriptor& game,
                             const RomEntry&       entry,
                             std::span<uint8_t>    dest)
{
    { src.scan() };
    { csrc.availableGames() } -> std::convertible_to<std::span<const GameDescriptor>>;
    { src.readRom(game, entry, dest) } -> std::same_as<bool>;
};

} // namespace cps1
