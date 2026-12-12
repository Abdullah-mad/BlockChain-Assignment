// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Minimal ERC-20 interface jo Lottery ko USDC ke liye chahiye.
interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @notice Chainlink VRF v2.5 coordinator ki minimal interface.
/// @dev Asal Chainlink interface ka naam IVRFCoordinatorV2Plus hai. Yahan sirf
///      wohi function rakha hai jo is assignment mein use hota hai, taake koi
///      external dependency na ho. Struct ke fields asal VRF v2.5
///      RandomWordsRequest se match karte hain.
interface IVRFCoordinatorV2Plus {
    struct RandomWordsRequest {
        bytes32 keyHash;
        uint256 subId;
        uint16 minimumRequestConfirmations;
        uint32 callbackGasLimit;
        uint32 numWords;
        bytes extraArgs;
    }

    function requestRandomWords(RandomWordsRequest calldata request) external returns (uint256 requestId);
}

/// @title Lottery
/// @notice Decentralized lottery: entry fee test USDC mein, draw Chainlink
///         Automation se trigger hota hai aur winner Chainlink VRF ke
///         verifiable random number se select hota hai.
contract Lottery {
    enum LotteryState {
        OPEN,
        CALCULATING
    }

    // --- Configuration (constructor se set, phir change nahi hoti) ---
    IERC20 public immutable usdc;
    IVRFCoordinatorV2Plus public immutable vrfCoordinator;
    uint256 public immutable subscriptionId;
    bytes32 public immutable keyHash;
    uint256 public immutable entryFee;
    uint256 public immutable interval;

    uint16 public constant REQUEST_CONFIRMATIONS = 3;
    uint32 public constant CALLBACK_GAS_LIMIT = 200_000;
    uint32 public constant NUM_WORDS = 1;

    // --- Lottery state ---
    address[] public players;
    uint256 public lastTimestamp;
    LotteryState public lotteryState;
    address public recentWinner;
    uint256 public currentRound;

    // --- Events ---
    event LotteryEntered(address indexed player, uint256 indexed round);
    event DrawRequested(uint256 indexed requestId, uint256 indexed round);
    event WinnerPicked(address indexed winner, uint256 prize, uint256 indexed round);

    // --- Errors ---
    error Lottery__NotOpen();
    error Lottery__EntryTransferFailed();
    error Lottery__UpkeepNotNeeded();
    error Lottery__OnlyCoordinator();
    error Lottery__NotCalculating();
    error Lottery__NoPlayers();
    error Lottery__NoRandomWords();
    error Lottery__PrizeTransferFailed();
    error Lottery__ZeroAddress();

    constructor(
        address usdcAddress,
        address vrfCoordinatorAddress,
        uint256 vrfSubscriptionId,
        bytes32 vrfKeyHash,
        uint256 lotteryEntryFee,
        uint256 lotteryInterval
    ) {
        if (usdcAddress == address(0) || vrfCoordinatorAddress == address(0)) {
            revert Lottery__ZeroAddress();
        }
        usdc = IERC20(usdcAddress);
        vrfCoordinator = IVRFCoordinatorV2Plus(vrfCoordinatorAddress);
        subscriptionId = vrfSubscriptionId;
        keyHash = vrfKeyHash;
        entryFee = lotteryEntryFee;
        interval = lotteryInterval;
        lotteryState = LotteryState.OPEN;
        lastTimestamp = block.timestamp;
        currentRound = 1;
    }

    /// @notice Lottery mein enter karo. Pehle USDC contract par is contract
    ///         ko entryFee ki approval (approve) deni hogi, phir yeh function
    ///         transferFrom se fee kheench lega.
    function enterLottery() external {
        if (lotteryState != LotteryState.OPEN) {
            revert Lottery__NotOpen();
        }
        bool success = usdc.transferFrom(msg.sender, address(this), entryFee);
        if (!success) {
            revert Lottery__EntryTransferFailed();
        }
        players.push(msg.sender);
        // forge-lint: disable-next-line(reentrancy-events)
        emit LotteryEntered(msg.sender, currentRound);
    }

    /// @notice Chainlink Automation is function ko bar bar check karta hai.
    /// @dev Upkeep tabhi needed hai jab: state OPEN ho, interval guzar gaya
    ///      ho, kam az kam 1 player ho, aur contract ke paas USDC pot ho.
    function checkUpkeep(bytes calldata /* checkData */ )
        external
        view
        returns (bool upkeepNeeded, bytes memory performData)
    {
        upkeepNeeded = _upkeepNeeded();
        performData = "";
    }

    function _upkeepNeeded() internal view returns (bool) {
        bool isOpen = lotteryState == LotteryState.OPEN;
        // Interval minutes mein hai; validator ki chand seconds ki
        // timestamp harkat se farq nahi parta.
        // forge-lint: disable-next-line(block-timestamp)
        bool timePassed = (block.timestamp - lastTimestamp) >= interval;
        bool hasPlayers = players.length > 0;
        bool hasBalance = usdc.balanceOf(address(this)) > 0;
        return isOpen && timePassed && hasPlayers && hasBalance;
    }

    /// @notice Automation yeh function call karta hai jab checkUpkeep true ho.
    /// @dev Conditions dobara check hoti hain (koi bhi call kar sakta hai,
    ///      is liye sirf checkUpkeep par bharosa nahi karte), phir state
    ///      CALCULATING ho jati hai aur VRF se random word manga jata hai.
    function performUpkeep(bytes calldata /* performData */ ) external {
        if (!_upkeepNeeded()) {
            revert Lottery__UpkeepNotNeeded();
        }
        lotteryState = LotteryState.CALCULATING;

        // extraArgs: VRF v2.5 mein payment ka tareeqa batata hai.
        // nativePayment = true ka matlab hai ke VRF ki fees subscription ke
        // native ETH balance se kategi (LINK se nahi). Encoding Chainlink ke
        // VRFV2PlusClient jaisi hai: pehle "VRF ExtraArgsV1" tag, phir bool.
        // Local mock coordinator isay ignore kar deta hai.
        // forge-lint: disable-next-line(unsafe-typecast)
        bytes memory extraArgs = abi.encodeWithSelector(bytes4(keccak256("VRF ExtraArgsV1")), true);

        uint256 requestId = vrfCoordinator.requestRandomWords(
            IVRFCoordinatorV2Plus.RandomWordsRequest({
                keyHash: keyHash,
                subId: subscriptionId,
                minimumRequestConfirmations: REQUEST_CONFIRMATIONS,
                callbackGasLimit: CALLBACK_GAS_LIMIT,
                numWords: NUM_WORDS,
                extraArgs: extraArgs
            })
        );
        // forge-lint: disable-next-line(reentrancy-events)
        emit DrawRequested(requestId, currentRound);
    }

    /// @notice VRF coordinator random words ke saath yeh callback call karta hai.
    /// @dev Sirf coordinator call kar sakta hai aur sirf CALCULATING state
    ///      mein, is liye ek hi round ke liye dobara fulfill (replay) revert
    ///      ho jata hai. Winner ko poora USDC pot milta hai, players clear
    ///      ho jate hain aur next round OPEN ho jata hai.
    function rawFulfillRandomWords(uint256 /* requestId */, uint256[] calldata randomWords) external {
        if (msg.sender != address(vrfCoordinator)) {
            revert Lottery__OnlyCoordinator();
        }
        if (lotteryState != LotteryState.CALCULATING) {
            revert Lottery__NotCalculating();
        }
        if (players.length == 0) {
            revert Lottery__NoPlayers();
        }
        if (randomWords.length == 0) {
            revert Lottery__NoRandomWords();
        }

        uint256 winnerIndex = randomWords[0] % players.length;
        address winner = players[winnerIndex];
        uint256 prize = usdc.balanceOf(address(this));
        uint256 finishedRound = currentRound;

        // State pehle update karo, phir external transfer (checks-effects-interactions).
        recentWinner = winner;
        delete players;
        lotteryState = LotteryState.OPEN;
        lastTimestamp = block.timestamp;
        currentRound = finishedRound + 1;

        emit WinnerPicked(winner, prize, finishedRound);

        bool success = usdc.transfer(winner, prize);
        if (!success) {
            revert Lottery__PrizeTransferFailed();
        }
    }

    // --- View helpers ---
    function getPlayers() external view returns (address[] memory) {
        return players;
    }

    function getPlayerCount() external view returns (uint256) {
        return players.length;
    }

    function getRecentWinner() external view returns (address) {
        return recentWinner;
    }

    function getLotteryState() external view returns (LotteryState) {
        return lotteryState;
    }

    function getCurrentRound() external view returns (uint256) {
        return currentRound;
    }

    function getPot() external view returns (uint256) {
        return usdc.balanceOf(address(this));
    }
}
