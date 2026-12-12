// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Class NFT (CNFT)
/// @notice Simple ERC-721 style NFT. Token IDs are sequential and start at 1.
contract ClassNFT {
    string public name = "Class NFT";
    string public symbol = "CNFT";

    uint256 private _nextTokenId = 1;

    mapping(uint256 => address) private _owners;
    mapping(address => uint256) private _balances;
    mapping(uint256 => string) private _tokenURIs;
    mapping(uint256 => address) private _approvals;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    function mint(address to, string memory uri) external returns (uint256 tokenId) {
        require(to != address(0), "Zero address");

        tokenId = _nextTokenId;
        _nextTokenId++;

        _owners[tokenId] = to;
        _balances[to]++;
        _tokenURIs[tokenId] = uri;

        emit Transfer(address(0), to, tokenId);
        return tokenId;
    }

    function ownerOf(uint256 tokenId) external view returns (address) {
        return _ownerOf(tokenId);
    }

    function balanceOf(address account) external view returns (uint256) {
        require(account != address(0), "Zero address");
        return _balances[account];
    }

    function tokenURI(uint256 tokenId) external view returns (string memory) {
        _ownerOf(tokenId);
        return _tokenURIs[tokenId];
    }

    function approve(address to, uint256 tokenId) external {
        address owner = _ownerOf(tokenId);
        require(msg.sender == owner, "Not token owner");

        _approvals[tokenId] = to;

        emit Approval(owner, to, tokenId);
    }

    function getApproved(uint256 tokenId) external view returns (address) {
        _ownerOf(tokenId);
        return _approvals[tokenId];
    }

    function transferFrom(address from, address to, uint256 tokenId) external {
        address owner = _ownerOf(tokenId);
        require(from == owner, "From is not owner");
        require(to != address(0), "Zero address");
        require(msg.sender == owner || msg.sender == _approvals[tokenId], "Not owner or approved");

        _approvals[tokenId] = address(0);
        _balances[from]--;
        _balances[to]++;
        _owners[tokenId] = to;

        emit Transfer(from, to, tokenId);
    }

    function _ownerOf(uint256 tokenId) internal view returns (address) {
        address owner = _owners[tokenId];
        require(owner != address(0), "Nonexistent token");
        return owner;
    }
}
