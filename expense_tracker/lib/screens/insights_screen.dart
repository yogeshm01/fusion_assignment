import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  Map<String, dynamic>? _insightsData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchInsights();
  }

  Future<void> _fetchInsights() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(Uri.parse('${ApiConstants.baseUrl}/insights'));
      if (response.statusCode == 200) {
        setState(() {
          _insightsData = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load insights');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading insights: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food': return Colors.orange;
      case 'Travel': return Colors.blue;
      case 'Shopping': return Colors.purple;
      default: return Colors.grey;
    }
  }

  List<PieChartSectionData> _generateChartData(Map<String, dynamic> breakdown) {
    List<PieChartSectionData> sections = [];
    breakdown.forEach((category, amount) {
      final double value = double.parse(amount.toString());
      if (value > 0) {
        sections.add(
          PieChartSectionData(
            color: _getCategoryColor(category),
            value: value,
            title: '\$${value.toStringAsFixed(0)}',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      }
    });

    if (sections.isEmpty) {
      // Add an empty section if no data
      sections.add(
        PieChartSectionData(
          color: Colors.grey[300],
          value: 1,
          title: '',
          radius: 50,
        )
      );
    }

    return sections;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Insights'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchInsights,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _insightsData == null
              ? const Center(child: Text('No insights available.'))
              : RefreshIndicator(
                  onRefresh: _fetchInsights,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Total Spending Card
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              children: [
                                const Text(
                                  'Total Spending This Week',
                                  style: TextStyle(fontSize: 16, color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '\$${double.parse(_insightsData!['totalSpendingThisWeek'].toString()).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Chart Card
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                const Text(
                                  'Category Breakdown',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  height: 200,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 2,
                                      centerSpaceRadius: 40,
                                      sections: _generateChartData(
                                          _insightsData!['categoryBreakdown'] as Map<String, dynamic>),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Legend
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: (_insightsData!['categoryBreakdown'] as Map<String, dynamic>)
                                      .keys
                                      .map((category) => Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: _getCategoryColor(category),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(category),
                                            ],
                                          ))
                                      .toList(),
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Insights Card
                        if (_insightsData!['insights'] != null && 
                            (_insightsData!['insights'] as List).isNotEmpty) ...[
                          const Text(
                            'Smart Insights',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ...(_insightsData!['insights'] as List).map((insight) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: const Icon(Icons.lightbulb, color: Colors.amber),
                                  title: Text(insight.toString()),
                                ),
                              )).toList(),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }
}
