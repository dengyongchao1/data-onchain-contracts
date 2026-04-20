// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DataVault - 直接存储模式
/// @notice 使用 mapping 存储密文或公开数据。
///         读取可通过 ethers.js / Infura / Alchemy 等 JSON-RPC 直接拿到当前值。
contract DataVault {
    struct Entry {
        address author;
        uint256 updatedAt;
        bytes value;
    }

    mapping(bytes32 => Entry) private _entries;
    bytes32[] private _keys;
    mapping(bytes32 => bool) private _known;

    event EntryUpdated(
        bytes32 indexed key,
        address indexed author,
        uint256 updatedAt
    );

    /// @notice 写入 / 更新一个条目。
    /// @param key   业务侧的键，建议用 keccak256(namespace || id) 保证不冲突
    /// @param value 原文或密文 (bytes)，对 16+ / 敏感内容请先用 DXNC 信封加密
    function setEntry(bytes32 key, bytes calldata value) external {
        _entries[key] = Entry({
            author: msg.sender,
            updatedAt: block.timestamp,
            value: value
        });
        if (!_known[key]) {
            _known[key] = true;
            _keys.push(key);
        }
        emit EntryUpdated(key, msg.sender, block.timestamp);
    }

    function getEntry(bytes32 key)
        external
        view
        returns (address author, uint256 updatedAt, bytes memory value)
    {
        Entry memory e = _entries[key];
        return (e.author, e.updatedAt, e.value);
    }

    function totalKeys() external view returns (uint256) {
        return _keys.length;
    }

    function keyAt(uint256 i) external view returns (bytes32) {
        return _keys[i];
    }
}
