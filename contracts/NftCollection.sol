// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title NftCollection
 * @dev Minimal ERC-721 compatible NFT implementation with max supply and admin-controlled minting
 */
contract NftCollection {
    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    string public name;
    string public symbol;

    uint256 public immutable maxSupply;
    uint256 public totalSupply;

    address private _admin;
    bool public mintPaused;

    string private _baseTokenURI;

    // tokenId => owner
    mapping(uint256 => address) private _owners;

    // owner => balance
    mapping(address => uint256) private _balances;

    // tokenId => approved address
    mapping(uint256 => address) private _tokenApprovals;

    // owner => operator => approved
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    /*//////////////////////////////////////////////////////////////
                               MODIFIERS
    //////////////////////////////////////////////////////////////*/
    modifier onlyAdmin() {
        require(msg.sender == _admin, "Not admin");
        _;
    }

    modifier tokenExists(uint256 tokenId) {
        require(_owners[tokenId] != address(0), "Token does not exist");
        _;
    }

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        string memory baseUri_
    ) {
        require(maxSupply_ > 0, "Max supply must be > 0");

        name = name_;
        symbol = symbol_;
        maxSupply = maxSupply_;
        _baseTokenURI = baseUri_;
        _admin = msg.sender;
    }

    /*//////////////////////////////////////////////////////////////
                         ERC-721 VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function balanceOf(address owner) public view returns (uint256) {
        require(owner != address(0), "Zero address");
        return _balances[owner];
    }

    function ownerOf(uint256 tokenId) public view tokenExists(tokenId) returns (address) {
        return _owners[tokenId];
    }

    function getApproved(uint256 tokenId) public view tokenExists(tokenId) returns (address) {
        return _tokenApprovals[tokenId];
    }

    function isApprovedForAll(address owner, address operator) public view returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    function tokenURI(uint256 tokenId) public view tokenExists(tokenId) returns (string memory) {
        return string(abi.encodePacked(_baseTokenURI, _toString(tokenId)));
    }

    function admin() external view returns (address) {
        return _admin;
    }

    /*//////////////////////////////////////////////////////////////
                         APPROVAL FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function approve(address to, uint256 tokenId) external tokenExists(tokenId) {
        address owner = ownerOf(tokenId);
        require(to != owner, "Approval to owner");
        require(
            msg.sender == owner || isApprovedForAll(owner, msg.sender),
            "Not authorized"
        );

        _tokenApprovals[tokenId] = to;
        emit Approval(owner, to, tokenId);
    }

    function setApprovalForAll(address operator, bool approved) external {
        require(operator != msg.sender, "Approve self");
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    /*//////////////////////////////////////////////////////////////
                         TRANSFER FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function transferFrom(address from, address to, uint256 tokenId) public tokenExists(tokenId) {
        address owner = ownerOf(tokenId);

        require(owner == from, "Incorrect owner");
        require(to != address(0), "Transfer to zero");
        require(
            msg.sender == owner ||
                msg.sender == getApproved(tokenId) ||
                isApprovedForAll(owner, msg.sender),
            "Not authorized"
        );

        _approve(address(0), tokenId);

        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);
    }

    function safeTransferFrom(address from, address to, uint256 tokenId) external {
        transferFrom(from, to, tokenId);
    }

    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata) external {
        transferFrom(from, to, tokenId);
    }

    /*//////////////////////////////////////////////////////////////
                          MINTING LOGIC
    //////////////////////////////////////////////////////////////*/
    function safeMint(address to, uint256 tokenId) external onlyAdmin {
        require(!mintPaused, "Mint paused");
        require(to != address(0), "Mint to zero");
        require(_owners[tokenId] == address(0), "Token already minted");
        require(totalSupply < maxSupply, "Max supply reached");

        _owners[tokenId] = to;
        _balances[to] += 1;
        totalSupply += 1;

        emit Transfer(address(0), to, tokenId);
    }

    function pauseMinting() external onlyAdmin {
        mintPaused = true;
    }

    function unpauseMinting() external onlyAdmin {
        mintPaused = false;
    }

    /*//////////////////////////////////////////////////////////////
                         INTERNAL HELPERS
    //////////////////////////////////////////////////////////////*/
    function _approve(address to, uint256 tokenId) internal {
        _tokenApprovals[tokenId] = to;
        emit Approval(ownerOf(tokenId), to, tokenId);
    }

    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }

        uint256 temp = value;
        uint256 digits;

        while (temp != 0) {
            digits++;
            temp /= 10;
        }

        bytes memory buffer = new bytes(digits);

        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }

        return string(buffer);
    }
}
