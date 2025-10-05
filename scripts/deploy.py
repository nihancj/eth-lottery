from brownie import Lottery, config, network
from scripts.helpful_scripts import get_account, get_price_feed

def deploy_lottery():
    account = get_account()
    lottery = Lottery.deploy(
        get_price_feed(),
        config["networks"][network.show_active()]["vrf_wrapper"],
        {"from": account},
        publish_source=config["networks"][network.show_active()].get("verify"),
    )
    return lottery

def main():
    deploy_lottery()
