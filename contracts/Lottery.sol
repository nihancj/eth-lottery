// SPDX-License-Identifier: MIT

pragma solidity ^0.8.4;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {LinkTokenInterface} from "@chainlink/contracts/src/v0.8/shared/interfaces/LinkTokenInterface.sol";
import {VRFV2PlusWrapperConsumerBase} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFV2PlusWrapperConsumerBase.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

contract Lottery is VRFV2PlusWrapperConsumerBase {
	address internal linkAddress;
	address internal wraperAddress;
	AggregatorV3Interface internal priceFeed;
	// uint256 internal requestId;
	uint256[] public randomWords;

	enum LotteryState {
		STARTED,
		CLOSED,
		CALCULATING_WINNER,
		FINISHED
	}
	LotteryState public lotteryState;
	uint256 public entryFeeInUSD = 2000000000000000000;
	address payable[] public players;
	uint256 public totalEntries;
	address payable internal owner;
	address payable[] public winners;
	uint32 internal totalWinners;

	constructor(address _priceFeed, address _wrapperAddress) 
		VRFV2PlusWrapperConsumerBase(_wrapperAddress)
	{
		owner = payable(msg.sender);
		priceFeed = AggregatorV3Interface(_priceFeed);
		lotteryState = LotteryState.CLOSED;
	}

	function enter() public payable {
		require(lotteryState == LotteryState.STARTED, "Lottery not STARTED");
		require(msg.value == getEntryFee(), "Pay the correct entry fee");
		players.push(payable(msg.sender));
		++totalEntries;
	}

	function getEntryFee() public view returns(uint256) {
		(,int256 price,,,) = priceFeed.latestRoundData();
		return (entryFeeInUSD * 10**priceFeed.decimals()) / uint256(price);
	}

	modifier onlyOwner {
		require(msg.sender == owner, "Not the owner");
		_;
	}

	function startLottery() public onlyOwner {
		require(lotteryState == LotteryState.CLOSED, "Lottery not CLOSED");
		lotteryState = LotteryState.STARTED;
	}

	function closeLottery() public onlyOwner {
		require(lotteryState == LotteryState.STARTED, "Lottery not STARTED");
		lotteryState = LotteryState.CLOSED;
	}

	function calculateWinner() public onlyOwner {
		require(lotteryState == LotteryState.CLOSED, "Lottery not CLOSED");
		lotteryState = LotteryState.CALCULATING_WINNER;
		requestRandomWords();
	}

	function publishWinner() internal {
		winners.push(players[randomWords[0]%totalEntries]);
		++totalWinners;
		lotteryState = LotteryState.FINISHED;
	}

	function payTheWinner() public payable onlyOwner {
		winners[totalWinners-1].transfer(address(this).balance);
		lotteryState = LotteryState.CLOSED;
	}

	function requestRandomWords() public onlyOwner {
		bytes memory extraArgs = VRFV2PlusClient._argsToBytes(
			VRFV2PlusClient.ExtraArgsV1({nativePayment: false})
		);
		requestRandomness( 100000, 3, 1, extraArgs);
	}

	function fulfillRandomWords(
		uint256 ,
		uint256[] memory _randomWords
	) internal override {
		randomWords = _randomWords;
		publishWinner();
	}

   function withdrawLink() public onlyOwner {
        LinkTokenInterface link = LinkTokenInterface(linkAddress);
        require(
            link.transfer(msg.sender, link.balanceOf(address(this))),
            "Unable to transfer"
        );
    }

	function emergencyWithdraw() public onlyOwner {
		owner.transfer(address(this).balance);
	}
}
