// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title Leaderboard
 * @dev Track top performers and sponsor challenges
 */
contract Leaderboard {
    address public owner;

    struct UserScore {
        address user;
        uint256 totalTasks;
        uint256 totalRLT;
        uint256 rank;
        string username;
    }

    struct Challenge {
        uint256 id;
        string name;
        string sponsor;
        uint256 prizePool;
        uint256 startTime;
        uint256 endTime;
        bool isActive;
        address[] winners;
    }

    mapping(address => UserScore) public scores;
    address[] public rankedUsers;

    uint256 private _challengeIdCounter;
    mapping(uint256 => Challenge) public challenges;

    event ScoreUpdated(address indexed user, uint256 tasks, uint256 rlt);
    event ChallengeCreated(uint256 indexed challengeId, string name, uint256 prizePool);
    event WinnerDeclared(uint256 indexed challengeId, address indexed winner, uint256 prize);

    constructor() {
        owner = msg.sender;
    }

    /**
     * @dev Update user score
     */
    function updateScore(
        address user,
        uint256 tasksCompleted,
        uint256 rltEarned,
        string memory username
    ) external {
        require(msg.sender == owner, "Not authorized");

        scores[user] = UserScore({
            user: user,
            totalTasks: tasksCompleted,
            totalRLT: rltEarned,
            rank: 0, // Calculated off-chain
            username: username
        });

        emit ScoreUpdated(user, tasksCompleted, rltEarned);
    }

    /**
     * @dev Create a sponsored challenge
     */
    function createChallenge(
        string memory name,
        string memory sponsor,
        uint256 duration
    ) external payable returns (uint256) {
        require(msg.value > 0, "Prize pool required");

        uint256 challengeId = _challengeIdCounter++;

        challenges[challengeId] = Challenge({
            id: challengeId,
            name: name,
            sponsor: sponsor,
            prizePool: msg.value,
            startTime: block.timestamp,
            endTime: block.timestamp + duration,
            isActive: true,
            winners: new address[](0)
        });

        emit ChallengeCreated(challengeId, name, msg.value);
        return challengeId;
    }

    /**
     * @dev Declare challenge winners
     */
    function declareWinners(uint256 challengeId, address[] memory winners) external {
        require(msg.sender == owner, "Not authorized");
        Challenge storage challenge = challenges[challengeId];
        require(challenge.isActive, "Challenge not active");
        require(block.timestamp >= challenge.endTime, "Challenge not ended");

        uint256 prizePerWinner = challenge.prizePool / winners.length;

        for (uint256 i = 0; i < winners.length; i++) {
            payable(winners[i]).transfer(prizePerWinner);
            emit WinnerDeclared(challengeId, winners[i], prizePerWinner);
        }

        challenge.winners = winners;
        challenge.isActive = false;
    }

    /**
     * @dev Get top N users
     */
    function getTopUsers(uint256 count) external view returns (address[] memory) {
        uint256 returnCount = count > rankedUsers.length ? rankedUsers.length : count;
        address[] memory topUsers = new address[](returnCount);

        for (uint256 i = 0; i < returnCount; i++) {
            topUsers[i] = rankedUsers[i];
        }

        return topUsers;
    }

    /**
     * @dev Update ranked users (off-chain computation)
     */
    function updateRankedUsers(address[] memory users) external {
        require(msg.sender == owner, "Not authorized");
        rankedUsers = users;
    }
}
