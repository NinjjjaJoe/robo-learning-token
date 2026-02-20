// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title RoboLearningToken (RLT)
 * @dev Learn-to-earn token for robot skill acquisition
 */
contract RoboLearningToken is ERC20, Ownable {
    address public proofOfTaskContract;
    address public dataMarketplace;

    mapping(address => uint256) public totalEarned;
    mapping(address => uint256) public tasksCompleted;

    event TokensEarned(address indexed user, uint256 amount, string reason);
    event TokensBurned(address indexed user, uint256 amount, string reason);

    constructor() ERC20("Robo Learning Token", "RLT") Ownable(msg.sender) {
        _mint(msg.sender, 1_000_000 * 10**decimals()); // Initial supply
    }

    /**
     * @dev Set authorized contracts
     */
    function setContracts(address _pot, address _marketplace) external onlyOwner {
        proofOfTaskContract = _pot;
        dataMarketplace = _marketplace;
    }

    /**
     * @dev Mint tokens as reward (only from authorized contracts)
     */
    function mintReward(address user, uint256 amount, string memory reason) external {
        require(
            msg.sender == proofOfTaskContract || msg.sender == dataMarketplace || msg.sender == owner(),
            "Not authorized"
        );

        _mint(user, amount);
        totalEarned[user] += amount;
        tasksCompleted[user]++;

        emit TokensEarned(user, amount, reason);
    }

    /**
     * @dev Burn tokens for marketplace purchases
     */
    function burnFrom(address user, uint256 amount, string memory reason) external {
        require(msg.sender == dataMarketplace || msg.sender == owner(), "Not authorized");

        _burn(user, amount);

        emit TokensBurned(user, amount, reason);
    }

    /**
     * @dev Get user stats
     */
    function getUserStats(address user) external view returns (
        uint256 balance,
        uint256 earned,
        uint256 tasks
    ) {
        return (balanceOf(user), totalEarned[user], tasksCompleted[user]);
    }
}
