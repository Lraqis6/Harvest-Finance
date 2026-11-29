// SPDX-License-Identifier: MIT
pragma solidity =0.8.10;

import "forge-std/Test.sol";
import {Mainnet} from "../src/Addresses.sol";
import {IERC20Like} from "../src/interfaces/IERC20Like.sol";

/// @notice 所有 fork 测试的公共基类：没有配置 RPC 时自动跳过，而不是报错
abstract contract ForkBase is Test {
    string internal rpcUrl;
    bool internal forked;

    /// @dev USDT（TetherToken，2017 年合约）的 approve/transfer 没有返回值，
    ///      而 IERC20Like 按标准 ERC20 声明为 returns (bool)，
    ///      Solidity 0.8 解码空 returndata 会直接 revert。
    ///      因此对 USDT 一律走低级 call，同时兼容「有返回值」和「无返回值」两种实现。
    function _approve(address token, address spender, uint256 amount) internal {
        (bool ok, bytes memory ret) =
            token.call(abi.encodeWithSelector(IERC20Like.approve.selector, spender, amount));
        require(ok && (ret.length == 0 || abi.decode(ret, (bool))), "approve failed");
    }

    function _transfer(address token, address to, uint256 amount) internal {
        (bool ok, bytes memory ret) =
            token.call(abi.encodeWithSelector(IERC20Like.transfer.selector, to, amount));
        require(ok && (ret.length == 0 || abi.decode(ret, (bool))), "transfer failed");
    }

    function _fork() internal {
        rpcUrl = vm.envOr("MAINNET_RPC_URL", string(""));
        if (bytes(rpcUrl).length == 0) {
            vm.skip(true);
            return;
        }
        vm.createSelectFork(rpcUrl, Mainnet.FORK_BLOCK);
        forked = true;
    }
}
