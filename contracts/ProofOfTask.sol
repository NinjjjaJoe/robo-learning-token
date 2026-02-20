// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IRoboLearningToken {
    function mintReward(address user, uint256 amount, string memory reason) external;
}

/**
 * @title ProofOfTask
 * @dev Verify robot task completion and mint RLT rewards
 */
contract ProofOfTask {
    IRoboLearningToken public rlt;
    address public owner;

    struct Task {
        uint256 id;
        string name;
        string description;
        uint256 rewardAmount;
        string difficulty; // "beginner", "intermediate", "advanced"
        bool isActive;
        uint256 completions;
    }

    struct TaskSubmission {
        uint256 taskId;
        address user;
        string sensorLogHash; // IPFS hash of robot sensor data
        string robotSignature; // TPM-signed proof
        uint256 timestamp;
        bool verified;
        bool rewarded;
    }

    uint256 private _taskIdCounter;
    uint256 private _submissionIdCounter;

    mapping(uint256 => Task) public tasks;
    mapping(uint256 => TaskSubmission) public submissions;
    mapping(address => uint256[]) public userSubmissions;
    mapping(address => uint256) public userTaskCount;

    // Authorized robot addresses (TPM-backed)
    mapping(address => bool) public authorizedRobots;

    event TaskCreated(uint256 indexed taskId, string name, uint256 reward);
    event TaskSubmitted(uint256 indexed submissionId, address indexed user, uint256 taskId);
    event TaskVerified(uint256 indexed submissionId, bool approved);
    event RewardMinted(address indexed user, uint256 amount);

    constructor(address _rlt) {
        rlt = IRoboLearningToken(_rlt);
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    /**
     * @dev Create a new task
     */
    function createTask(
        string memory name,
        string memory description,
        uint256 rewardAmount,
        string memory difficulty
    ) external onlyOwner returns (uint256) {
        uint256 taskId = _taskIdCounter++;

        tasks[taskId] = Task({
            id: taskId,
            name: name,
            description: description,
            rewardAmount: rewardAmount,
            difficulty: difficulty,
            isActive: true,
            completions: 0
        });

        emit TaskCreated(taskId, name, rewardAmount);
        return taskId;
    }

    /**
     * @dev Submit task completion proof
     */
    function submitTask(
        uint256 taskId,
        string memory sensorLogHash,
        string memory robotSignature
    ) external returns (uint256) {
        require(tasks[taskId].isActive, "Task not active");

        uint256 submissionId = _submissionIdCounter++;

        submissions[submissionId] = TaskSubmission({
            taskId: taskId,
            user: msg.sender,
            sensorLogHash: sensorLogHash,
            robotSignature: robotSignature,
            timestamp: block.timestamp,
            verified: false,
            rewarded: false
        });

        userSubmissions[msg.sender].push(submissionId);

        emit TaskSubmitted(submissionId, msg.sender, taskId);
        return submissionId;
    }

    /**
     * @dev Verify submission and mint reward
     */
    function verifySubmission(uint256 submissionId, bool approved) external onlyOwner {
        TaskSubmission storage submission = submissions[submissionId];
        require(!submission.verified, "Already verified");

        submission.verified = true;

        if (approved && !submission.rewarded) {
            Task storage task = tasks[submission.taskId];
            
            // Mint RLT reward
            rlt.mintReward(submission.user, task.rewardAmount, task.name);
            
            submission.rewarded = true;
            task.completions++;
            userTaskCount[submission.user]++;

            emit RewardMinted(submission.user, task.rewardAmount);
        }

        emit TaskVerified(submissionId, approved);
    }

    /**
     * @dev Auto-verify (for trusted robot signatures)
     */
    function autoVerifySubmission(uint256 submissionId, address robotAddress) external onlyOwner {
        require(authorizedRobots[robotAddress], "Robot not authorized");

        TaskSubmission storage submission = submissions[submissionId];
        require(!submission.verified, "Already verified");

        submission.verified = true;

        if (!submission.rewarded) {
            Task storage task = tasks[submission.taskId];
            
            rlt.mintReward(submission.user, task.rewardAmount, task.name);
            
            submission.rewarded = true;
            task.completions++;
            userTaskCount[submission.user]++;

            emit RewardMinted(submission.user, task.rewardAmount);
        }

        emit TaskVerified(submissionId, true);
    }

    /**
     * @dev Authorize a robot TPM address
     */
    function authorizeRobot(address robotAddress) external onlyOwner {
        authorizedRobots[robotAddress] = true;
    }

    /**
     * @dev Get user's submissions
     */
    function getUserSubmissions(address user) external view returns (uint256[] memory) {
        return userSubmissions[user];
    }

    /**
     * @dev Toggle task status
     */
    function toggleTaskStatus(uint256 taskId) external onlyOwner {
        tasks[taskId].isActive = !tasks[taskId].isActive;
    }
}
