// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Lottery {
    address public manager;
    address payable[] public players;
    address payable public winner;
    bool public isComplete;
    bool public claimed;
    
    event LotteryReset();
    
    constructor() {
        manager = msg.sender;
        isComplete = false;
        claimed = false;
    }

    modifier restricted() {
        require(msg.sender == manager, "Only manager can call this function");
        _;
    }

    function getManager() public view returns (address) {
        return manager;
    }

    function getWinner() public view returns (address) {
        return winner;
    }

    function status() public view returns (bool) {
        return isComplete;
    }
    
    function enter() public payable {
        require(msg.value >= 0.001 ether, "Minimum entry fee is 0.001 ETH");
        require(!isComplete, "Lottery is already completed");
        players.push(payable(msg.sender));
    }
    
    function pickWinner() public restricted {
        require(players.length > 0, "No players in the lottery");
        require(!isComplete, "Lottery is already completed");
        uint index = random() % players.length;
        winner = players[index];
        isComplete = true;
    }
   
    function random() private view returns (uint) {
        return uint(keccak256(abi.encodePacked(
            block.prevrandao,
            block.timestamp,
            players.length
        )));
    }
    
    function claimPrize() public {
        require(msg.sender == winner, "Only winner can claim prize");
        require(isComplete, "Lottery is not completed");
        require(!claimed, "Prize already claimed");
        winner.transfer(address(this).balance);
        claimed = true;
    }
    
    function getPlayers() public view returns (address payable[] memory) {
        return players;
    }
    
    function resetLottery() public restricted {
        require(isComplete, "Lottery must be completed first");
        isComplete = false;
        winner = payable(address(0)); // ✅ CORRECTION ICI
        players = new address payable[](0);
        claimed = false;
        emit LotteryReset();
    }
}

//0x8EfAf81E1C7eab7d052c32862ED930A95c63b3BF
