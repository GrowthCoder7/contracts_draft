// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CumulativeAgent is Ownable {
    address public authorizedBrain; // The Phala TEE Address
    IERC20 public csplToken;

    // Events the TEE Brain listens to
    event IntentReceived(address indexed sender, uint256 amount, bytes ciphertext);
    event BatchExecuted(uint256 totalAmount, bytes result);

    constructor(address _csplToken) Ownable(msg.sender) {
        csplToken = IERC20(_csplToken);
    }

    function setBrain(address _brain) external onlyOwner {
        authorizedBrain = _brain;
    }

    // 1. INGEST: Personal Agents call this to deposit funds + secrets
    function submitIntent(uint256 amount, bytes calldata ciphertext) external {
        // Pull tokens from the Personal Agent to this Aggregator
        require(csplToken.transferFrom(msg.sender, address(this), amount), "Transfer failed");
        
        // Emit the event so the TEE Brain sees it
        emit IntentReceived(msg.sender, amount, ciphertext);
    }

    // 2. EXECUTE: Only the TEE Brain can trigger the real swap on Shardeum
    function executeBatch(address target, uint256 value, bytes calldata data) external returns (bytes memory) {
        require(msg.sender == authorizedBrain, "Only Brain authorized");
        
        // Approve the target (Uniswap Router) to spend the pooled tokens
        csplToken.approve(target, type(uint256).max);

        // Execute the Plaintext Swap
        (bool success, bytes memory result) = target.call{value: value}(data);
        require(success, "Batch execution failed");
        
        emit BatchExecuted(value, result);
        return result;
    }
}