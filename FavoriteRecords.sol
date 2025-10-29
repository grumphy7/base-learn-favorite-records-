// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title FavoriteRecords
/// @notice Contract for managing approved albums and user favorites
contract FavoriteRecords {
    /// @notice Mapping of album name → approved (true/false)
    mapping(string => bool) public approvedRecords;
    /// @notice Nested mapping: user address → (album name → favorite true/false)
    mapping(address => mapping(string => bool)) private userFavorites;
    /// @notice List of approved album names (to allow iteration)
    string[] private approvedList;
    
    /// @notice Error to revert when album is not approved
    /// @param album The album name attempted
    error NotApproved(string album);
    
    /// @notice Constructor loads the list of approved albums
    constructor() {
        _addApproved("Thriller");
        _addApproved("Back in Black");
        _addApproved("The Bodyguard");
        _addApproved("The Dark Side of the Moon");
        _addApproved("Their Greatest Hits (1971-1975)");
        _addApproved("Hotel California");
        _addApproved("Come On Over");
        _addApproved("Rumours");
        _addApproved("Saturday Night Fever");
    }
    
    /// @notice Internal helper to add an album to approvedRecords and approvedList
    /// @param album The album name to approve
    function _addApproved(string memory album) internal {
        approvedRecords[album] = true;
        approvedList.push(album);
    }
    
    /// @notice Returns the list of all approved albums
    /// @return allAlbums The array of approved album names
    function getApprovedRecords() public view returns (string[] memory allAlbums) {
        return approvedList;
    }
    
    /// @notice Allows a user to add an album to their favorites if approved
    /// @param album The album name to add
    function addRecord(string memory album) public {
        if (!approvedRecords[album]) {
            revert NotApproved(album);
        }
        userFavorites[msg.sender][album] = true;
    }
    
    /// @notice Returns the list of favorite albums for a given user address
    /// @param user The user address to query
    /// @return favorites List of album names favorited by the user
    function getUserFavorites(address user) public view returns (string[] memory favorites) {
        // Count how many favorites user has
        uint count = 0;
        for (uint i = 0; i < approvedList.length; i++) {
            if (userFavorites[user][approvedList[i]]) {
                count++;
            }
        }
        // Create array and fill it
        favorites = new string[](count);
        uint idx = 0;
        for (uint i = 0; i < approvedList.length; i++) {
            string memory album = approvedList[i];
            if (userFavorites[user][album]) {
                favorites[idx] = album;
                idx++;
            }
        }
        return favorites;
    }
    
    /// @notice Resets the sender’s favorites, removing all their favorite flags
    function resetUserFavorites() public {
        for (uint i = 0; i < approvedList.length; i++) {
            string memory album = approvedList[i];
            if (userFavorites[msg.sender][album]) {
                userFavorites[msg.sender][album] = false;
            }
        }
    }
}
