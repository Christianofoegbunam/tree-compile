import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.5.4/index.ts';
import { assertEquals } from 'https://deno.land/std@0.170.0/testing/asserts.ts';

Clarinet.test({
  name: "Tree Tracking: Planter can register successfully",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const planter = accounts.get('wallet_1')!;

    const block = chain.mineBlock([
      Tx.contractCall('tree-tracking', 'register-planter', 
        [types.utf8('EcoWarrior')], 
        planter.address
      )
    ]);

    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectOk().expectBool(true);
  }
});

Clarinet.test({
  name: "Tree Tracking: Can log tree planting",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const planter = accounts.get('wallet_1')!;

    // First register the planter
    chain.mineBlock([
      Tx.contractCall('tree-tracking', 'register-planter', 
        [types.utf8('EcoWarrior')], 
        planter.address
      )
    ]);

    const block = chain.mineBlock([
      Tx.contractCall('tree-tracking', 'log-tree-planting', 
        [
          types.utf8('oak'), 
          types.utf8('45.6789,-122.3456'), 
          types.uint(50),
          types.none()
        ], 
        planter.address
      )
    ]);

    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectOk().expectUint(1);
  }
});

Clarinet.test({
  name: "Tree Tracking: Can create reforestation project",
  async fn(chain: Chain, accounts: Map<string, Account>) {
    const deployer = accounts.get('deployer')!;
    const projectCreator = accounts.get('wallet_1')!;

    const block = chain.mineBlock([
      Tx.contractCall('tree-tracking', 'create-reforestation-project', 
        [
          types.utf8('Urban Forest Restoration'), 
          types.utf8('Reforest downtown green spaces'),
          types.uint(100),
          types.uint(130),
          types.uint(500),
          types.uint(1000),
          types.uint(10000)
        ], 
        projectCreator.address
      )
    ]);

    assertEquals(block.receipts.length, 1);
    block.receipts[0].result.expectOk().expectUint(1);
  }
});