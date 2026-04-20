// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DataLogger - 日志事件模式
/// @notice 只通过事件记录数据，不写 storage，Gas 显著更低。
///         读取路径：The Graph 索引 -> GraphQL 查询。
contract DataLogger {
    event DataLogged(
        bytes32 indexed topic,
        address indexed author,
        uint256 timestamp,
        bytes payload
    );

    event DataTagged(
        bytes32 indexed topic,
        address indexed author,
        string tag
    );

    function log(bytes32 topic, bytes calldata payload) external {
        emit DataLogged(topic, msg.sender, block.timestamp, payload);
    }

    function logTagged(
        bytes32 topic,
        string calldata tag,
        bytes calldata payload
    ) external {
        emit DataTagged(topic, msg.sender, tag);
        emit DataLogged(topic, msg.sender, block.timestamp, payload);
    }
}
