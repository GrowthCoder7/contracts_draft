// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "erc6551/interfaces/IERC6551Account.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

contract AgentAccount is IERC6551Account {
    address public authorizedBrain;

    receive() external payable {}

    function setBrain(address _brain) external {
        require(msg.sender == owner(), "Only NFT Owner");
        authorizedBrain = _brain;
    }

    function execute(address target, uint256 value, bytes calldata data) external payable returns (bytes memory) {
        require(msg.sender == owner() || msg.sender == authorizedBrain, "Unauthorized");
        (bool success, bytes memory result) = target.call{value: value}(data);
        require(success, "Execution failed");
        return result;
    }

    function owner() public view returns (address) {
        (uint256 chainId, address tokenContract, uint256 tokenId) = token();
        if (chainId != block.chainid) return address(0);
        return IERC721(tokenContract).ownerOf(tokenId);
    }

    function token() public view returns (uint256, address, uint256) {
        bytes memory footer = new bytes(0x60);
        assembly { extcodecopy(address(), add(footer, 0x20), 0x2d, 0x60) }
        return abi.decode(footer, (uint256, address, uint256));
    }

    function state() external pure returns (uint256) { return 0; }
    function isValidSigner(address, bytes calldata) external pure returns (bytes4) { return 0x1626ba7e; }
}