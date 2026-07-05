import glob
import os
import re

repos = {
    'bill_repository.dart': ['getBillById', 'updateBill', 'deleteBill', 'getBills'],
    'wishlist_repository.dart': ['getWishlistById', 'updateWishlist', 'deleteWishlist', 'getWishlists'],
    'subscription_repository.dart': ['getSubscriptionById', 'updateSubscription', 'deleteSubscription', 'getSubscriptions'],
    'client_repository.dart': ['getClientById', 'insertClient', 'updateClient', 'deleteClient', 'getClients'],
    'project_repository.dart': ['getProjectById', 'insertProject', 'updateProject', 'deleteProject', 'getProjects'],
    'pending_payment_repository.dart': ['getPendingPaymentById', 'insertPendingPayment', 'updatePendingPayment', 'deletePendingPayment', 'getPendingPayments'],
    'investment_repository.dart': ['getInvestmentById', 'insertInvestment', 'updateInvestment', 'deleteInvestment', 'getInvestments']
}

for repo, methods in repos.items():
    path = os.path.join('lib', 'data', 'repositories', repo)
    if os.path.exists(path):
        with open(path, 'r') as f:
            content = f.read()
        
        # Add methods inside the abstract class
        for method in methods:
            if method not in content:
                content = content.replace('}', f'  dynamic {method}(dynamic arg1, [dynamic arg2]) => throw UnimplementedError();\n}}')
        
        with open(path, 'w') as f:
            f.write(content)

print('Repositories updated.')
