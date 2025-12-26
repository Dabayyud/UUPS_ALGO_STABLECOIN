// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "lib/forge-std/src/Script.sol";
import {Vm} from "lib/forge-std/src/Vm.sol";
import {MockV3Aggregator} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {MockERC20} from "test/MockERC20.t.sol";
import {DecenSCImplementationV2} from "../src/DecenSCImplementation2.sol";

contract HelperConfig is Script {
    struct NetworkConfig {
        address wethUsdPriceFeed;
        address wETH;
        uint256 deployerKey;
    }

    NetworkConfig public activeNetworkConfig;

    uint8 public constant DECIMALS = 8; // 8 decimal places for price feeds (standard for Chainlink)
    int256 public constant ETH_USD_PRICE = 4300e8; // $4,300
    uint256 public constant ETH_INITIAL_SUPPLY = 1000 * 1e18; // 1000 wETH for testing
    uint256 public DEFAULT_ANVIL_KEY = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;


    constructor() {
        if (block.chainid == 11155111) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    function getSepoliaEthConfig() public view returns (NetworkConfig memory) {
        return NetworkConfig({
            wethUsdPriceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306,
            wETH: 0xdd13E55209Fd76AfE204dBda4007C227904f0a81,
            deployerKey: vm.envUint("PRIVATE_KEY") // Get the private key from the environment variable
        });
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        vm.startBroadcast();
        MockV3Aggregator ethUsdPriceFeed = new MockV3Aggregator(
            DECIMALS,
            ETH_USD_PRICE
        );
        MockERC20 wETH = new MockERC20("Wrapped Ether", "wETH", ETH_INITIAL_SUPPLY);
        vm.stopBroadcast();

        return NetworkConfig({
            wethUsdPriceFeed: address(ethUsdPriceFeed),
            wETH: address(wETH),
            deployerKey: DEFAULT_ANVIL_KEY
        });
    }

    function getActiveNetworkConfig() public view returns (address, address, uint256) {
        return (activeNetworkConfig.wethUsdPriceFeed, activeNetworkConfig.wETH, activeNetworkConfig.deployerKey);
    }

    function getTokenAddresses() public view returns (address[] memory) {
        address[] memory tokenAddresses = new address[](1);
        tokenAddresses[0] = activeNetworkConfig.wETH;
        return tokenAddresses;
    }

    function getPriceFeedAddresses() public view returns (address[] memory) {
        address[] memory priceFeedAddresses = new address[](1);
        priceFeedAddresses[0] = activeNetworkConfig.wethUsdPriceFeed;
        return priceFeedAddresses;
    }

}
