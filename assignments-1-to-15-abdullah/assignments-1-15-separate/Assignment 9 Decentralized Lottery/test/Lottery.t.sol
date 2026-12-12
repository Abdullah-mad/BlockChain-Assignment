// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Lottery} from "../src/Lottery.sol";
import {MockUSDC, MockVRFCoordinator} from "../src/Mocks.sol";

/// @notice Foundry cheatcodes ki minimal interface (koi external dependency nahi).
interface Vm {
    function prank(address msgSender) external;
    function warp(uint256 newTimestamp) external;
    function expectRevert() external;
    function expectRevert(bytes4 revertData) external;
}

contract LotteryTest {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    MockUSDC internal usdc;
    MockVRFCoordinator internal coordinator;
    Lottery internal lottery;

    uint256 internal constant ENTRY_FEE = 1e6; // 1 USDC (6 decimals)
    uint256 internal constant INTERVAL = 300; // 5 minutes
    uint256 internal constant SUBSCRIPTION_ID = 123;
    bytes32 internal constant KEY_HASH =
        0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae;

    address internal constant PLAYER_1 = address(0xA1);
    address internal constant PLAYER_2 = address(0xA2);
    address internal constant PLAYER_3 = address(0xA3);

    function setUp() public {
        usdc = new MockUSDC();
        coordinator = new MockVRFCoordinator();
        lottery = new Lottery(
            address(usdc), address(coordinator), SUBSCRIPTION_ID, KEY_HASH, ENTRY_FEE, INTERVAL
        );

        usdc.mint(PLAYER_1, 10e6);
        usdc.mint(PLAYER_2, 10e6);
        usdc.mint(PLAYER_3, 10e6);
    }

    // --- Helpers ---

    function _enter(address player) internal {
        vm.prank(player);
        usdc.approve(address(lottery), ENTRY_FEE);
        vm.prank(player);
        lottery.enterLottery();
    }

    function _enterAndWarp() internal {
        _enter(PLAYER_1);
        _enter(PLAYER_2);
        vm.warp(block.timestamp + INTERVAL + 1);
    }

    function _assertEq(uint256 a, uint256 b, string memory message) internal pure {
        require(a == b, message);
    }

    function _assertEq(address a, address b, string memory message) internal pure {
        require(a == b, message);
    }

    function _assertTrue(bool condition, string memory message) internal pure {
        require(condition, message);
    }

    function _assertFalse(bool condition, string memory message) internal pure {
        require(!condition, message);
    }

    // --- Tests ---

    function testPlayerEntersPayingEntryFee() public {
        _enter(PLAYER_1);

        _assertEq(usdc.balanceOf(PLAYER_1), 9e6, "player balance should drop by entry fee");
        _assertEq(usdc.balanceOf(address(lottery)), ENTRY_FEE, "pot should hold entry fee");
        _assertEq(lottery.getPlayerCount(), 1, "one player expected");
        _assertEq(lottery.players(0), PLAYER_1, "player should be recorded");
        _assertEq(lottery.getCurrentRound(), 1, "first round expected");
    }

    function testEntryWithoutApproveReverts() public {
        // Approval diye baghair enter karne par transferFrom fail hoga.
        vm.prank(PLAYER_1);
        vm.expectRevert();
        lottery.enterLottery();

        _assertEq(lottery.getPlayerCount(), 0, "no player should be added");
        _assertEq(usdc.balanceOf(PLAYER_1), 10e6, "balance should be unchanged");
    }

    function testEntryWithInsufficientBalanceReverts() public {
        address brokePlayer = address(0xB1);
        vm.prank(brokePlayer);
        usdc.approve(address(lottery), ENTRY_FEE);

        vm.prank(brokePlayer);
        vm.expectRevert();
        lottery.enterLottery();

        _assertEq(lottery.getPlayerCount(), 0, "no player should be added");
    }

    function testCheckUpkeepFalseBeforeIntervalTrueAfter() public {
        _enter(PLAYER_1);

        (bool neededBefore,) = lottery.checkUpkeep("");
        _assertFalse(neededBefore, "upkeep should be false before interval");

        vm.warp(block.timestamp + INTERVAL + 1);
        (bool neededAfter,) = lottery.checkUpkeep("");
        _assertTrue(neededAfter, "upkeep should be true after interval with players");
    }

    function testCheckUpkeepFalseWithNoPlayers() public {
        vm.warp(block.timestamp + INTERVAL + 1);
        (bool needed,) = lottery.checkUpkeep("");
        _assertFalse(needed, "upkeep should be false with no players / empty pot");
    }

    function testPerformUpkeepRequestsDrawAndBlocksEntries() public {
        _enterAndWarp();

        lottery.performUpkeep("");

        _assertTrue(
            lottery.getLotteryState() == Lottery.LotteryState.CALCULATING,
            "state should be CALCULATING"
        );
        _assertEq(coordinator.lastRequestId(), 1, "VRF request should be recorded");
        _assertEq(coordinator.lastConsumer(), address(lottery), "lottery should be the consumer");
        _assertEq(coordinator.lastSubId(), SUBSCRIPTION_ID, "subscription id should match");

        // CALCULATING state mein nayi entry blocked hai.
        vm.prank(PLAYER_3);
        usdc.approve(address(lottery), ENTRY_FEE);
        vm.prank(PLAYER_3);
        vm.expectRevert(Lottery.Lottery__NotOpen.selector);
        lottery.enterLottery();
    }

    function testPerformUpkeepRevertsWhenNotNeeded() public {
        _enter(PLAYER_1);
        // Interval abhi nahi guzra, is liye performUpkeep revert hona chahiye.
        vm.expectRevert(Lottery.Lottery__UpkeepNotNeeded.selector);
        lottery.performUpkeep("");
    }

    function testFulfillPicksWinnerPaysPotAndOpensNextRound() public {
        _enterAndWarp();
        lottery.performUpkeep("");

        uint256 requestId = coordinator.lastRequestId();
        // randomWord = 1, players = [PLAYER_1, PLAYER_2] => winner PLAYER_2.
        coordinator.fulfillRandomWords(requestId, address(lottery), 1);

        _assertEq(lottery.getRecentWinner(), PLAYER_2, "winner should be player 2");
        // PLAYER_2: 10 - 1 (entry) + 2 (poora pot) = 11 USDC.
        _assertEq(usdc.balanceOf(PLAYER_2), 11e6, "winner should receive full pot");
        _assertEq(usdc.balanceOf(PLAYER_1), 9e6, "loser keeps post-entry balance");
        _assertEq(usdc.balanceOf(address(lottery)), 0, "pot should be empty after payout");

        // Next round open ho gaya hai.
        _assertTrue(
            lottery.getLotteryState() == Lottery.LotteryState.OPEN, "state should be OPEN again"
        );
        _assertEq(lottery.getPlayerCount(), 0, "players should be cleared");
        _assertEq(lottery.getCurrentRound(), 2, "round should increment");

        // Next round mein nayi entry kaam karti hai.
        _enter(PLAYER_3);
        _assertEq(lottery.getPlayerCount(), 1, "new round entry should work");
        _assertEq(lottery.players(0), PLAYER_3, "new player should be recorded");
    }

    function testReplayFulfillReverts() public {
        _enterAndWarp();
        lottery.performUpkeep("");
        uint256 requestId = coordinator.lastRequestId();
        coordinator.fulfillRandomWords(requestId, address(lottery), 0);

        // Round khatam ho chuka hai; wahi fulfill dobara chalana revert hoga
        // kyunke state ab CALCULATING nahi hai.
        vm.expectRevert(Lottery.Lottery__NotCalculating.selector);
        coordinator.fulfillRandomWords(requestId, address(lottery), 0);
    }

    function testNonCoordinatorCannotFulfill() public {
        _enterAndWarp();
        lottery.performUpkeep("");

        uint256[] memory randomWords = new uint256[](1);
        randomWords[0] = 0;

        vm.prank(PLAYER_1);
        vm.expectRevert(Lottery.Lottery__OnlyCoordinator.selector);
        lottery.rawFulfillRandomWords(1, randomWords);
    }
}
