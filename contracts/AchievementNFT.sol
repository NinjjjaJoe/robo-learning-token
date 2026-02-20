// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title AchievementNFT
 * @dev Gamified achievement badges for robot learners
 */
contract AchievementNFT is ERC721URIStorage, Ownable {
    uint256 private _tokenIdCounter;

    struct Achievement {
        string name;
        string description;
        string tier; // "bronze", "silver", "gold", "platinum"
        uint256 threshold; // Tasks needed to unlock
        bool isActive;
        uint256 totalMinted;
    }

    mapping(uint256 => Achievement) public achievements;
    mapping(address => uint256[]) public userAchievements;
    mapping(uint256 => mapping(address => bool)) public hasAchievement;

    uint256 private _achievementTypeCounter;

    event AchievementCreated(uint256 indexed achievementId, string name, string tier);
    event AchievementUnlocked(address indexed user, uint256 indexed achievementId, uint256 tokenId);

    constructor() ERC721("Robo Achievement", "ROBO-ACH") Ownable(msg.sender) {}

    /**
     * @dev Create a new achievement type
     */
    function createAchievement(
        string memory name,
        string memory description,
        string memory tier,
        uint256 threshold
    ) external onlyOwner returns (uint256) {
        uint256 achievementId = _achievementTypeCounter++;

        achievements[achievementId] = Achievement({
            name: name,
            description: description,
            tier: tier,
            threshold: threshold,
            isActive: true,
            totalMinted: 0
        });

        emit AchievementCreated(achievementId, name, tier);
        return achievementId;
    }

    /**
     * @dev Mint achievement NFT to user
     */
    function mintAchievement(
        address user,
        uint256 achievementId,
        string memory ipfsMetadata
    ) external onlyOwner returns (uint256) {
        require(achievements[achievementId].isActive, "Achievement not active");
        require(!hasAchievement[achievementId][user], "Already has achievement");

        uint256 tokenId = _tokenIdCounter++;

        _safeMint(user, tokenId);
        _setTokenURI(tokenId, ipfsMetadata);

        hasAchievement[achievementId][user] = true;
        userAchievements[user].push(tokenId);
        achievements[achievementId].totalMinted++;

        emit AchievementUnlocked(user, achievementId, tokenId);
        return tokenId;
    }

    /**
     * @dev Get user's achievements
     */
    function getUserAchievements(address user) external view returns (uint256[] memory) {
        return userAchievements[user];
    }

    /**
     * @dev Check if user has specific achievement
     */
    function checkAchievement(uint256 achievementId, address user) external view returns (bool) {
        return hasAchievement[achievementId][user];
    }

    /**
     * @dev Soulbound: Cannot transfer achievements
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal virtual override returns (address) {
        address from = _ownerOf(tokenId);
        if (from != address(0) && to != address(0)) {
            revert("Achievements are soulbound");
        }
        return super._update(to, tokenId, auth);
    }
}
