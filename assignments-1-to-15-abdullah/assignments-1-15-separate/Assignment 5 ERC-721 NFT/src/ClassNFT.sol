// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ClassNFT (Assignment 5) - ERC-721 NFT
/// @notice Class NFT (CNFT): har token unique hai, us ka apna token ID aur
///         tokenURI hai. Mint, ownerOf, approve aur transferFrom shaamil hain.
contract ClassNFT {
    string public name = "Class NFT";
    string public symbol = "CNFT";

    /// @notice Agla token ID jo mint hoga. IDs 1 se shuru hotay hain.
    uint256 public nextTokenId = 1;

    mapping(uint256 => address) private _owners;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => string) private _tokenURIs;
    mapping(uint256 => address) public getApproved;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    error TokenDoesNotExist();
    error NotOwnerOrApproved();
    error InvalidAddress();

    /// @notice Naya NFT mint karo. Har mint par naya, munfarid token ID milta hai.
    /// @param to Kis address ko NFT milega.
    /// @param uri Token ki metadata ka link (masalan ipfs://...).
    /// @return tokenId Naye NFT ka ID.
    function mint(address to, string memory uri) external returns (uint256 tokenId) {
        if (to == address(0)) revert InvalidAddress();
        tokenId = nextTokenId;
        nextTokenId++;
        _owners[tokenId] = to;
        balanceOf[to]++;
        _tokenURIs[tokenId] = uri;
        emit Transfer(address(0), to, tokenId);
    }

    /// @notice Batao ke is token ID ka owner kaun hai.
    function ownerOf(uint256 tokenId) public view returns (address) {
        address owner = _owners[tokenId];
        if (owner == address(0)) revert TokenDoesNotExist();
        return owner;
    }

    /// @notice Token ki metadata ka link.
    function tokenURI(uint256 tokenId) external view returns (string memory) {
        if (_owners[tokenId] == address(0)) revert TokenDoesNotExist();
        return _tokenURIs[tokenId];
    }

    /// @notice Kisi address ko is ek NFT ko transfer karne ki ijazat do.
    // forge-lint: disable-next-item(missing-events-access-control)
    function approve(address approved, uint256 tokenId) external {
        address owner = ownerOf(tokenId);
        if (msg.sender != owner) revert NotOwnerOrApproved();
        getApproved[tokenId] = approved;
        emit Approval(owner, approved, tokenId);
    }

    /// @notice NFT ek wallet se doosray ko bhejo. Sirf owner ya approved
    ///         address ye kar sakta hai.
    // forge-lint: disable-next-item(missing-events-access-control)
    function transferFrom(address from, address to, uint256 tokenId) external {
        address owner = ownerOf(tokenId);
        if (owner != from) revert NotOwnerOrApproved();
        if (msg.sender != owner && msg.sender != getApproved[tokenId]) {
            revert NotOwnerOrApproved();
        }
        if (to == address(0)) revert InvalidAddress();

        getApproved[tokenId] = address(0);
        balanceOf[from]--;
        balanceOf[to]++;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }
}
