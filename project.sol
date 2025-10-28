// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Land Record Management
 * @dev A simple smart contract to manage land ownership and transfer on the blockchain.
 */
contract LandRecordManagement {

    // Structure to represent a land parcel
    struct Land {
        uint256 id;
        string location;
        uint256 area; // in square meters
        address currentOwner;
        bool isRegistered;
    }

    // Mapping from land ID to Land details
    mapping(uint256 => Land) public lands;

    // Mapping to track registered owners
    mapping(address => bool) public registeredOwners;

    // Contract owner
    address public admin;

    // Events
    event LandRegistered(uint256 indexed id, string location, uint256 area, address indexed owner);
    event OwnershipTransferred(uint256 indexed id, address indexed oldOwner, address indexed newOwner);

    constructor() {
        admin = msg.sender;
    }

    /**
     * @dev Registers a new land record
     * @param _id Unique land ID
     * @param _location Description or location of the land
     * @param _area Total land area in square meters
     * @param _owner Owner address
     */
    function registerLand(uint256 _id, string memory _location, uint256 _area, address _owner) external {
        require(msg.sender == admin, "Only admin can register land");
        require(!lands[_id].isRegistered, "Land already registered");

        lands[_id] = Land({
            id: _id,
            location: _location,
            area: _area,
            currentOwner: _owner,
            isRegistered: true
        });

        registeredOwners[_owner] = true;

        emit LandRegistered(_id, _location, _area, _owner);
    }

    /**
     * @dev Transfers ownership of a registered land to a new owner
     * @param _id Land ID
     * @param _newOwner Address of the new owner
     */
    function transferOwnership(uint256 _id, address _newOwner) external {
        require(lands[_id].isRegistered, "Land not registered");
        require(msg.sender == lands[_id].currentOwner, "Only current owner can transfer");

        address oldOwner = lands[_id].currentOwner;
        lands[_id].currentOwner = _newOwner;

        registeredOwners[_newOwner] = true;

        emit OwnershipTransferred(_id, oldOwner, _newOwner);
    }

    /**
     * @dev Returns land details
     * @param _id Land ID
     */
    function getLandDetails(uint256 _id) external view returns (Land memory) {
        require(lands[_id].isRegistered, "Land not found");
        return lands[_id];
    }
}
