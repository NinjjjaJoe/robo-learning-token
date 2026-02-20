// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IRoboLearningToken {
    function mintReward(address user, uint256 amount, string memory reason) external;
    function burnFrom(address user, uint256 amount, string memory reason) external;
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

/**
 * @title DataMarketplace
 * @dev Buy/sell robot sensor datasets with RLT
 */
contract DataMarketplace {
    IRoboLearningToken public rlt;
    address public owner;
    uint256 public platformFeePercent = 200; // 2% = 200 basis points

    struct Dataset {
        uint256 id;
        address seller;
        string name;
        string description;
        string dataType; // "lidar", "trajectory", "vision", "imu"
        string ipfsHash;
        uint256 priceRLT;
        uint256 sales;
        bool isActive;
        uint256 listedAt;
    }

    struct Purchase {
        uint256 datasetId;
        address buyer;
        uint256 pricePaid;
        uint256 timestamp;
    }

    uint256 private _datasetIdCounter;
    uint256 private _purchaseIdCounter;

    mapping(uint256 => Dataset) public datasets;
    mapping(uint256 => Purchase) public purchases;
    mapping(address => uint256[]) public sellerDatasets;
    mapping(address => uint256[]) public buyerPurchases;
    mapping(uint256 => mapping(address => bool)) public hasPurchased;

    event DatasetListed(uint256 indexed datasetId, address indexed seller, string name, uint256 price);
    event DatasetPurchased(uint256 indexed datasetId, address indexed buyer, uint256 price);
    event RevenueDistributed(address indexed seller, uint256 amount, uint256 platformFee);

    constructor(address _rlt) {
        rlt = IRoboLearningToken(_rlt);
        owner = msg.sender;
    }

    /**
     * @dev List a dataset for sale
     */
    function listDataset(
        string memory name,
        string memory description,
        string memory dataType,
        string memory ipfsHash,
        uint256 priceRLT
    ) external returns (uint256) {
        require(priceRLT > 0, "Price must be > 0");

        uint256 datasetId = _datasetIdCounter++;

        datasets[datasetId] = Dataset({
            id: datasetId,
            seller: msg.sender,
            name: name,
            description: description,
            dataType: dataType,
            ipfsHash: ipfsHash,
            priceRLT: priceRLT,
            sales: 0,
            isActive: true,
            listedAt: block.timestamp
        });

        sellerDatasets[msg.sender].push(datasetId);

        emit DatasetListed(datasetId, msg.sender, name, priceRLT);
        return datasetId;
    }

    /**
     * @dev Purchase a dataset with RLT
     */
    function purchaseDataset(uint256 datasetId) external {
        Dataset storage dataset = datasets[datasetId];
        require(dataset.isActive, "Dataset not active");
        require(!hasPurchased[datasetId][msg.sender], "Already purchased");
        require(msg.sender != dataset.seller, "Cannot buy own dataset");

        uint256 price = dataset.priceRLT;

        // Calculate fees
        uint256 platformFee = (price * platformFeePercent) / 10000;
        uint256 sellerAmount = price - platformFee;

        // Transfer RLT from buyer
        require(rlt.transferFrom(msg.sender, address(this), price), "Transfer failed");

        // Pay seller
        require(rlt.transferFrom(address(this), dataset.seller, sellerAmount), "Seller payment failed");

        // Platform keeps fee
        require(rlt.transferFrom(address(this), owner, platformFee), "Fee transfer failed");

        // Record purchase
        uint256 purchaseId = _purchaseIdCounter++;
        purchases[purchaseId] = Purchase({
            datasetId: datasetId,
            buyer: msg.sender,
            pricePaid: price,
            timestamp: block.timestamp
        });

        hasPurchased[datasetId][msg.sender] = true;
        buyerPurchases[msg.sender].push(purchaseId);
        dataset.sales++;

        emit DatasetPurchased(datasetId, msg.sender, price);
        emit RevenueDistributed(dataset.seller, sellerAmount, platformFee);
    }

    /**
     * @dev Get seller's datasets
     */
    function getSellerDatasets(address seller) external view returns (uint256[] memory) {
        return sellerDatasets[seller];
    }

    /**
     * @dev Get buyer's purchases
     */
    function getBuyerPurchases(address buyer) external view returns (uint256[] memory) {
        return buyerPurchases[buyer];
    }

    /**
     * @dev Check if user has access to dataset
     */
    function hasAccess(uint256 datasetId, address user) external view returns (bool) {
        return datasets[datasetId].seller == user || hasPurchased[datasetId][user];
    }

    /**
     * @dev Update platform fee (owner only)
     */
    function updatePlatformFee(uint256 newFee) external {
        require(msg.sender == owner, "Not owner");
        require(newFee <= 500, "Fee too high"); // Max 5%
        platformFeePercent = newFee;
    }

    /**
     * @dev Toggle dataset status
     */
    function toggleDatasetStatus(uint256 datasetId) external {
        require(datasets[datasetId].seller == msg.sender, "Not seller");
        datasets[datasetId].isActive = !datasets[datasetId].isActive;
    }
}
