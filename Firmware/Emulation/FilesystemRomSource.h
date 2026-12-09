#pragma once
#include "Rom/RomDefs.h"
#include <filesystem>
#include <span>
#include <vector>

namespace cps1
{

/// @brief RomSource backend that discovers game sets from the host filesystem.
///
/// Expected directory layout:
/// @code
///   <basePath>/
///     sf2/          <- one sub-directory per game
///     sf2ce/
///     megaman/
///     ...
/// @endcode
///
/// @ref scan enumerates sub-directories without a hardcoded game database.
/// @ref readRom opens files from disk on demand, with no caching.
class FilesystemRomSource
{
public:
    /// @brief Construct with the root directory that contains game sub-folders.
    /// @param basePath Absolute path to the @c ROMS/ directory.
    explicit FilesystemRomSource(const std::filesystem::path& basePath);

    /// @brief Enumerate all sub-directories of @c basePath as available games.
    void scan();

    /// @brief Return the list built by the last @ref scan call.
    [[nodiscard]] std::span<const GameDescriptor> availableGames() const;

    /// @brief Read @c entry.size bytes from @c basePath/game.id/entry.filename
    ///        into @c dest.
    /// @return @c false if the file cannot be opened or @c dest is too small.
    [[nodiscard]] bool readRom(const GameDescriptor& game,
                               const RomEntry&       entry,
                               std::span<uint8_t>    dest);

private:
    std::filesystem::path      basePath;
    std::vector<GameDescriptor> available;
};

} // namespace cps1
