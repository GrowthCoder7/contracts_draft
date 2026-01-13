// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CumulativeAgent {
    address public brainTEE; // The Phala TEE address

    event TradeExecuted(string action, uint256 amount);

    constructor(address _brainTEE) {
        brainTEE = _brainTEE;
    }

    // Only the TEE can trigger this after it has decrypted the Inco result
    function executeBatch(uint8 signal) external {
        require(msg.sender == brainTEE, "Unauthorized: Only the Brain can execute");

        if (signal >= 2) { // Example: If 2 or more agents voted 'Buy'
            emit TradeExecuted("Aggregated BUY", signal);
            // logic to swap on Uniswap or transfer funds
        } else {
            emit TradeExecuted("Aggregated SELL/HOLD", signal);
        }
    }
}