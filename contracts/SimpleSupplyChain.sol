// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SimpleSupplyChain {
    address public producer; // contract deployer is the producer

    struct TransferEvent {
        address from;
        address to;
        uint256 timestamp;
    }

    struct Product {
        string productId;
        string description;
        string metadataHash;
        address currentOwner;
        bool exists;
        bool recalled;
    }

    mapping(string => Product) private products;
    mapping(string => TransferEvent[]) private history;

    event ProductRegistered(string indexed productId, address indexed producer, string description, string metadataHash, uint256 timestamp);
    event OwnershipTransferred(string indexed productId, address indexed from, address indexed to, uint256 timestamp);
    event ProductRecalled(string indexed productId, address indexed producer, uint256 timestamp);

    modifier onlyProducer() {
        require(msg.sender == producer, "Only producer allowed");
        _;
    }

    modifier productExists(string memory productId) {
        require(products[productId].exists, "Product does not exist");
        _;
    }

    modifier onlyOwnerOf(string memory productId) {
        require(products[productId].exists, "Product does not exist");
        require(msg.sender == products[productId].currentOwner, "Only current owner allowed");
        _;
    }

    constructor() {
        producer = msg.sender;
    }

    function registerProduct(string calldata productId, string calldata description, string calldata metadataHash) external onlyProducer {
        require(!products[productId].exists, "ProductId already registered");
        products[productId] = Product(productId, description, metadataHash, msg.sender, true, false);
        history[productId].push(TransferEvent(address(0), msg.sender, block.timestamp));
        emit ProductRegistered(productId, msg.sender, description, metadataHash, block.timestamp);
    }

    function transferOwnership(string calldata productId, address to) external productExists(productId) onlyOwnerOf(productId) {
        require(to != address(0), "Invalid recipient");
        require(!products[productId].recalled, "Product has been recalled; cannot transfer");
        address from = products[productId].currentOwner;
        products[productId].currentOwner = to;
        history[productId].push(TransferEvent(from, to, block.timestamp));
        emit OwnershipTransferred(productId, from, to, block.timestamp);
    }

    function getProduct(string calldata productId) external view productExists(productId)
        returns (string memory id, string memory description, string memory metadataHash, address currentOwner, bool recalled)
    {
        Product storage p = products[productId];
        return (p.productId, p.description, p.metadataHash, p.currentOwner, p.recalled);
    }

    function getHistory(string calldata productId) external view productExists(productId) returns (TransferEvent[] memory) {
        return history[productId];
    }

    function recallProduct(string calldata productId) external onlyProducer productExists(productId) {
        products[productId].recalled = true;
        emit ProductRecalled(productId, msg.sender, block.timestamp);
    }

    function productExistsPublic(string calldata productId) external view returns (bool) {
        return products[productId].exists;
    }
}
