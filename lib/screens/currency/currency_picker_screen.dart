import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/currencies.dart';
import '../../model/currency_model.dart';
import '../../providers/currency_provider.dart';

class CurrencyPickerScreen extends StatefulWidget {
  const CurrencyPickerScreen({super.key});

  @override
  State<CurrencyPickerScreen> createState() =>
      _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState
    extends State<CurrencyPickerScreen> {
  final TextEditingController searchController =
      TextEditingController();

  List<CurrencyModel> filteredCurrencies =
      worldCurrencies;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_search);
  }

  void _search() {
    final query = searchController.text.toLowerCase();

    setState(() {
      filteredCurrencies = worldCurrencies.where((currency) {
        return currency.name
                .toLowerCase()
                .contains(query) ||
            currency.country
                .toLowerCase()
                .contains(query) ||
            currency.code
                .toLowerCase()
                .contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<CurrencyProvider>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: const Color(0xfff5f7fb),

        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black,
          centerTitle: true,
          title: const Text(
            "Choose Currency",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: Column(
          children: [

            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Select your preferred currency",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText:
                      "Search currency...",
                  prefixIcon: const Icon(
                    Icons.search,
                  ),

                  suffixIcon: searchController
                          .text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                          ),
                          onPressed: () {
                            searchController
                                .clear();
                          },
                        )
                      : null,

                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),
                    borderSide:
                        BorderSide.none,
                  ),

                  enabledBorder:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                            18),
                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 22,
              ),
              child: Align(
                alignment:
                    Alignment.centerLeft,
                child: Text(
                  "${filteredCurrencies.length} currencies",
                  style: TextStyle(
                    color:
                        Colors.grey.shade600,
                    fontWeight:
                        FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                physics:
                    const BouncingScrollPhysics(),
                itemCount:
                    filteredCurrencies.length,

                itemBuilder:
                    (context, index) {
                  final currency =
                      filteredCurrencies[
                          index];

                  final selected =
                      currency.code ==
                          provider
                              .selectedCurrency
                              .code;

                  return Padding(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 15,
                      vertical: 6,
                    ),

                    child:
                        AnimatedContainer(
                      duration:
                          const Duration(
                              milliseconds:
                                  250),

                      decoration:
                          BoxDecoration(
                        color: selected
                            ? Colors
                                .blue.shade50
                            : Colors.white,

                        borderRadius:
                            BorderRadius
                                .circular(
                                    18),

                        border: Border.all(
                          color: selected
                              ? Colors.blue
                              : Colors.grey
                                  .shade200,
                          width:
                              selected
                                  ? 2
                                  : 1,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors
                                .black
                                .withOpacity(
                                    .04),
                            blurRadius: 10,
                            offset:
                                const Offset(
                                    0, 4),
                          ),
                        ],
                      ),

                      child: ListTile(
                        contentPadding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),

                        leading: Text(
                          currency.flag,
                          style:
                              const TextStyle(
                            fontSize: 32,
                          ),
                        ),

                        title: Text(
                          currency.name,
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        subtitle: Text(
                          currency.country,
                        ),

                        trailing: Row(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [

                            Column(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .end,
                              children: [

                                Text(
                                  currency
                                      .symbol,
                                  style:
                                      const TextStyle(
                                    fontSize:
                                        18,
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),

                                Text(
                                  currency
                                      .code,
                                  style:
                                      const TextStyle(
                                    color: Colors
                                        .grey,
                                    fontSize:
                                        11,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                                width: 15),

                            AnimatedSwitcher(
                              duration:
                                  const Duration(
                                      milliseconds:
                                          250),

                              child: selected
                                  ? const Icon(
                                      Icons
                                          .check_circle,
                                      key:
                                          ValueKey(
                                              1),
                                      color: Colors
                                          .green,
                                    )
                                  : const SizedBox(
                                      width: 24,
                                      key:
                                          ValueKey(
                                              2),
                                    ),
                            ),
                          ],
                        ),

                        onTap: () async {
                          await provider
                              .changeCurrency(
                                  currency);

                          if (context
                              .mounted) {
                            Navigator.pop(
                                context);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}