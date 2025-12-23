// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract NftCollection is ERC721, Ownable, ReentrancyGuard {
    /// @notice Maximum number of tokens that can ever be minted
    uint256 public immutable maxSupply;

    /// @notice Total number of tokens currently in existence
    uint256 public totalSupply;

    /// @notice Next token ID for auto-increment minting
    uint256 private _nextTokenId = 1;

    /// @notice Base URI for token metadata
    string private _baseTokenURI;

    /// @notice Controls whether minting is allowed
    bool public mintingPaused;

    event MintingPaused(address indexed by);
    event MintingUnpaused(address indexed by);

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        string memory baseURI_
    ) ERC721(name_, symbol_) Ownable(msg.sender) {
        require(maxSupply_ > 0, "Max supply must be > 0");
        maxSupply = maxSupply_;
        _baseTokenURI = baseURI_;
    }

    // ---------------------------------------------------------------------
    // Minting
    // ---------------------------------------------------------------------

    /// @notice Mint with explicit tokenId
    function safeMint(address to, uint256 tokenId)
        external
        onlyOwner
        nonReentrant
    {
        require(!mintingPaused, "Minting is paused");
        require(to != address(0), "Invalid to address");
        require(tokenId > 0 && tokenId <= maxSupply, "Invalid tokenId");
        require(totalSupply < maxSupply, "Max supply reached");

        _safeMint(to, tokenId);
        totalSupply += 1;
    }

    /// @notice Auto-increment mint (scalable minting pattern)
    function mintNext(address to)
        external
        onlyOwner
        nonReentrant
    {
        require(!mintingPaused, "Minting is paused");
        require(to != address(0), "Invalid to address");
        require(totalSupply < maxSupply, "Max supply reached");

        uint256 tokenId = _nextTokenId;
        _nextTokenId += 1;

        _safeMint(to, tokenId);
        totalSupply += 1;
    }

    // ---------------------------------------------------------------------
    // Burning
    // ---------------------------------------------------------------------

    function burn(uint256 tokenId) external nonReentrant {
        address owner = ownerOf(tokenId);
        require(
            _isAuthorized(owner, msg.sender, tokenId),
            "Caller is not owner nor approved"
        );

        _burn(tokenId);
        totalSupply -= 1;
    }

    // ---------------------------------------------------------------------
    // Minting Control
    // ---------------------------------------------------------------------

    function pauseMinting() external onlyOwner {
        require(!mintingPaused, "Already paused");
        mintingPaused = true;
        emit MintingPaused(msg.sender);
    }

    function unpauseMinting() external onlyOwner {
        require(mintingPaused, "Not paused");
        mintingPaused = false;
        emit MintingUnpaused(msg.sender);
    }

    // ---------------------------------------------------------------------
    // Metadata
    // ---------------------------------------------------------------------

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
    }

    function getBaseURI() external view returns (string memory) {
        return _baseTokenURI;
}
}

