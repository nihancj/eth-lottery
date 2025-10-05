from brownie import accounts, Lottery, network
from scripts.helpful_scripts import get_account, LOCAL_DEVELOPMENT_ENVIRONMENTS
from scripts.deploy import deploy_lottery

def test_getEntryFee():
    account = get_account()
    lottery = deploy_lottery()
    entryFee = lottery.getEntryFee({"from": account})
    assert entryFee > 0

def test_enter():
    account = get_account()
    lottery = deploy_lottery()
    entryFee = lottery.getEntryFee({"from": account})
    tx = lottery.enter({"from": account, "value": entryFee})
    tx.wait(1)
    assert lottery.totalEntries() == 1
    assert lottery.players(0) == account.address

    if(network.show_active() in LOCAL_DEVELOPMENT_ENVIRONMENTS):
        return

    account2 = accounts.add()
    tx2 = lottery.enter({"from": account, "value": entryFee})
    tx2.wait(1)
    assert lottery.totalEntries() == 2
    assert lottery.players(1) == account2.address


