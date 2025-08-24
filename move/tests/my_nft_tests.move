#[test_only]
module my_nft::testnet_soulbound_nft_tests;

use std::string;
use sui::test_scenario;
use my_nft::testnet_soulbound_nft::{Self, TestnetSoulboundNFT};

const ADMIN: address = @0xAD;
const USER1: address = @0x1;

#[test]
fun test_mint_nft_success() {
    let mut scenario = test_scenario::begin(ADMIN);

    // First transaction: mint NFT
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let name = b"Test Soulbound NFT";
        let description = b"A test NFT for unit testing";
        let url = b"https://example.com/test-nft.png";

        testnet_soulbound_nft::mint_to_sender(name, description, url, ctx);
    };

    // Second transaction: verify NFT
    test_scenario::next_tx(&mut scenario, ADMIN);
    {
        let nft = test_scenario::take_from_sender<TestnetSoulboundNFT>(&scenario);

        assert!(testnet_soulbound_nft::name(&nft) == &string::utf8(b"Test Soulbound NFT"), 0);
        assert!(testnet_soulbound_nft::description(&nft) == &string::utf8(b"A test NFT for unit testing"), 1);

        test_scenario::return_to_sender(&scenario, nft);
    };

    test_scenario::end(scenario);
}

#[test]
fun test_nft_minted_event() {
    let mut scenario = test_scenario::begin(ADMIN);

    // First transaction: mint NFT
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let name = b"Event Test NFT";
        let description = b"Testing event emission";
        let url = b"https://example.com/event-test.png";

        testnet_soulbound_nft::mint_to_sender(name, description, url, ctx);
    };

    // Second transaction: verify event
    let effects = test_scenario::next_tx(&mut scenario, ADMIN);

    // Verify event was emitted
    let events = test_scenario::num_user_events(&effects);
    assert!(events == 1, 2);

    test_scenario::end(scenario);
}

#[test]
fun test_update_description() {
    let mut scenario = test_scenario::begin(ADMIN);

    // First transaction: mint NFT
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let name = b"Update Test NFT";
        let description = b"Original description";
        let url = b"https://example.com/update-test.png";

        testnet_soulbound_nft::mint_to_sender(name, description, url, ctx);
    };

    // Second transaction: update description
    test_scenario::next_tx(&mut scenario, ADMIN);
    {
        let mut nft = test_scenario::take_from_sender<TestnetSoulboundNFT>(&scenario);
        let new_description = b"Updated description";
        let ctx = test_scenario::ctx(&mut scenario);

        testnet_soulbound_nft::update_description(&mut nft, new_description, ctx);

        assert!(testnet_soulbound_nft::description(&nft) == &string::utf8(new_description), 3);

        test_scenario::return_to_sender(&scenario, nft);
    };

    test_scenario::end(scenario);
}

#[test]
fun test_transfer_nft() {
    let mut scenario = test_scenario::begin(ADMIN);

    // First transaction: mint NFT
    {
        let ctx = test_scenario::ctx(&mut scenario);
        let name = b"Transfer Test NFT";
        let description = b"Testing transfer functionality";
        let url = b"https://example.com/transfer-test.png";

        testnet_soulbound_nft::mint_to_sender(name, description, url, ctx);
    };

    // Second transaction: transfer NFT to USER1
    test_scenario::next_tx(&mut scenario, ADMIN);
    {
        let nft = test_scenario::take_from_sender<TestnetSoulboundNFT>(&scenario);
        let ctx = test_scenario::ctx(&mut scenario);

        testnet_soulbound_nft::transfer(nft, USER1, ctx);
    };

    // Third transaction: verify transfer
    test_scenario::next_tx(&mut scenario, USER1);
    {
        let transferred_nft = test_scenario::take_from_sender<TestnetSoulboundNFT>(&scenario);

        assert!(testnet_soulbound_nft::name(&transferred_nft) == &string::utf8(b"Transfer Test NFT"), 4);

        test_scenario::return_to_sender(&scenario, transferred_nft);
    };

    test_scenario::end(scenario);
}
