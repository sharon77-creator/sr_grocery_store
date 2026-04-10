import 'package:flutter/material.dart';
import 'cart_manager.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> clearEntireCart() async {
    await CartManager.clearCart();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    var cartItems =
    List<Map<String, dynamic>>.from(
        CartManager.getCartItems());

    double totalPrice = 0;

    for (var item in cartItems) {
      totalPrice +=
          (item['price'] as num).toDouble() *
              item['quantity'];
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 32,
              width: 32,
            ),
            const SizedBox(width: 8),
            const Text(
              "SR Grocery Store",
              style:
              TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: "Clear Cart",
              onPressed: () async {
                await clearEntireCart();
              },
            )
        ],
      ),

      body: cartItems.isEmpty
          ? Center(
        child: FadeTransition(
          opacity: _controller,
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: const [
              Icon(
                Icons.shopping_cart_outlined,
                size: 90,
                color: Colors.grey,
              ),
              SizedBox(height: 10),
              Text(
                "Your Cart is Empty",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold),
              ),
            ],
          ),
        ),
      )
          : Column(
        children: [

          Expanded(
            child: ListView.builder(
              padding:
              const EdgeInsets.all(12),
              itemCount:
              cartItems.length,
              itemBuilder:
                  (context, index) {

                var item =
                cartItems[index];

                return Dismissible(
                  key: Key(
                      item['productId'] ??
                          "${item['name']}_$index"),

                  background: Container(
                    alignment:
                    Alignment.centerLeft,
                    padding:
                    const EdgeInsets.symmetric(
                        horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius:
                      BorderRadius.circular(
                          12),
                    ),
                    child: const Icon(
                      Icons.bookmark,
                      color:
                      Colors.white,
                    ),
                  ),

                  secondaryBackground:
                  Container(
                    alignment:
                    Alignment.centerRight,
                    padding:
                    const EdgeInsets.symmetric(
                        horizontal: 20),
                    decoration:
                    BoxDecoration(
                      color: Colors.red,
                      borderRadius:
                      BorderRadius
                          .circular(
                          12),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color:
                      Colors.white,
                    ),
                  ),

                  confirmDismiss:
                      (direction) async {

                    if (direction ==
                        DismissDirection
                            .startToEnd) {
                      ScaffoldMessenger
                          .of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                              "Saved for later"),
                        ),
                      );
                      return false;
                    }

                    return await showDialog(
                      context: context,
                      builder:
                          (context) =>
                          AlertDialog(
                            title:
                            const Text(
                                "Remove Item"),
                            content: Text(
                                "Remove ${item['name']} from cart?"),
                            actions: [
                              TextButton(
                                onPressed:
                                    () =>
                                    Navigator.pop(
                                        context,
                                        false),
                                child:
                                const Text(
                                    "Cancel"),
                              ),
                              TextButton(
                                onPressed:
                                    () =>
                                    Navigator.pop(
                                        context,
                                        true),
                                child:
                                const Text(
                                    "Remove"),
                              ),
                            ],
                          ),
                    );
                  },

                  onDismissed:
                      (direction) async {
                    await CartManager
                        .removeItem(
                        index);
                    setState(() {});
                  },

                  child: Card(
                    margin:
                    const EdgeInsets
                        .symmetric(
                        vertical: 6),
                    elevation: 4,
                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                          12),
                    ),
                    child: Padding(
                      padding:
                      const EdgeInsets
                          .all(10),
                      child: Row(
                        children: [

                          ClipRRect(
                            borderRadius:
                            BorderRadius
                                .circular(
                                8),
                            child:
                            Image.asset(
                              'assets/${item['image']}',
                              width: 70,
                              height: 70,
                              fit: BoxFit
                                  .cover,
                            ),
                          ),

                          const SizedBox(
                              width: 12),

                          Expanded(
                            child:
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [

                                Text(
                                  item[
                                  'name'],
                                  style:
                                  const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize:
                                    16,
                                  ),
                                ),

                                const SizedBox(
                                    height:
                                    4),

                                Text(
                                  "₹ ${item['price']} per ${item['unit']}",
                                ),

                                const SizedBox(
                                    height:
                                    6),

                                Row(
                                  children: [

                                    IconButton(
                                      icon:
                                      const Icon(
                                          Icons.remove_circle_outline),
                                      onPressed:
                                          () async {
                                        if (item['quantity'] >
                                            1) {
                                          await CartManager
                                              .decreaseQuantity(
                                              index);
                                          setState(
                                                  () {});
                                        }
                                      },
                                    ),

                                    Text(
                                      "${item['quantity']}",
                                      style:
                                      const TextStyle(
                                        fontSize:
                                        16,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),

                                    IconButton(
                                      icon:
                                      const Icon(
                                          Icons.add_circle_outline),
                                      onPressed:
                                          () async {
                                        await CartManager
                                            .increaseQuantity(
                                            index);
                                        setState(
                                                () {});
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding:
            const EdgeInsets
                .symmetric(
                horizontal: 16,
                vertical: 12),
            decoration:
            BoxDecoration(
              color:
              Colors.green
                  .shade100,
              borderRadius:
              const BorderRadius
                  .vertical(
                  top: Radius
                      .circular(
                      16)),
            ),
            child: Column(
              children: [

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
                  children: [
                    const Text(
                      "Total:",
                      style:
                      TextStyle(
                        fontSize:
                        18,
                        fontWeight:
                        FontWeight
                            .bold,
                      ),
                    ),
                    Text(
                      "₹ $totalPrice",
                      style:
                      const TextStyle(
                        fontSize:
                        18,
                        fontWeight:
                        FontWeight
                            .bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 10),

                SizedBox(
                  width:
                  double.infinity,
                  height: 45,
                  child:
                  ElevatedButton(
                    onPressed:
                        () {
                      Navigator
                          .push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                              PaymentScreen(
                                cartItems:
                                cartItems,
                                totalPrice:
                                totalPrice,
                              ),
                        ),
                      );
                    },
                    child: const Text(
                        "Proceed to Payment"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
