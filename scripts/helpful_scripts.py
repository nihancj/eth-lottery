from brownie import network, config, accounts, MockV3Aggregator

LOCAL_DEVELOPMENT_ENVIRONMENTS = [ 'development', 'ganache-local', 'mainnet-fork-dev' ]

DECIMALS = 8
STARTING_PRICE = 4_000_000_000_00

def get_account():
    if(network.show_active() in LOCAL_DEVELOPMENT_ENVIRONMENTS):
        return accounts[0];
    return accounts.add(config["wallets"]["from_key"])

def get_price_feed():
    if(network.show_active() not in LOCAL_DEVELOPMENT_ENVIRONMENTS[:2]):
        return config["networks"][network.show_active()]["price_feed"]
    
    if(len(MockV3Aggregator) > 0):
        return MockV3Aggregator[-1].address

    return MockV3Aggregator.deploy(
            DECIMALS,
            STARTING_PRICE,
            {"from": get_account()},
    ).address
