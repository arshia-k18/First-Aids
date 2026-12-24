import 'package:flutter/material.dart';
import 'package:lifeready_mobile/core/models/scenario.dart';
import 'package:lifeready_mobile/core/services/api_service.dart';

class ScenarioScreen extends StatefulWidget {
  final Scenario scenario;
  final ApiService api;
  const ScenarioScreen({super.key, required this.scenario, required this.api});
  @override
  State<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends State<ScenarioScreen> {
  String _currentNode = 'start';
  List<SceneSafetyHotspot> _tappedHotspots = [];
  ScenarioAction? _chosenAction;
  ScenarioAttemptResult? _result;
  bool _submitting = false;
  String? _error;
  
  bool get _sceneSafetyComplete => _tappedHotspots.isNotEmpty;

  Future<void> _submitAction(ScenarioAction action) async {
    setState(() {
      _chosenAction = action;
      _submitting = true;
      _error = null;
    });
    try {
      final result = await widget.api.postJson(
        '/scenarios/${widget.scenario.id}/attempt/',
        {'chosen_action_id': action.id, 'time_to_decide_seconds': 0},
      );
      if (mounted) {
        setState(() {
          _result = ScenarioAttemptResult.fromJson(result);
          _currentNode = _result!.node;
          _submitting = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() { 
          _error = e.toString(); 
          _submitting = false; 
        });
      }
    }
  }

  void _tapHotspot(String hotspotId) {
    if (!_tappedHotspots.any((h) => h.id == hotspotId)) {
      setState(() {
        _tappedHotspots.add(
          widget.scenario.sceneSafetyHotspots.firstWhere((h) => h.id == hotspotId),
        );
      });
    }
  }

  List<Widget> _buildHotspotMarkers() {
    return widget.scenario.sceneSafetyHotspots.map((hotspot) {
      final tapped = _tappedHotspots.any((h) => h.id == hotspot.id);
      return Positioned(
        left: hotspot.x - 12,
        top: hotspot.y - 12,
        child: GestureDetector(
          onTap: () => _tapHotspot(hotspot.id),
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: tapped ? Colors.green : Colors.orange,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Center(
              child: Icon(Icons.warning, color: Colors.white, size: 16),
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.scenario.title),
          actions: [IconButton(icon: const Icon(Icons.info_outline), onPressed: () {})],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.scenario.initialSituation,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  // ✅ 1. Display the current stage/node
                  Text(
                    'مرحله / Stage: $_currentNode',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    Text(
                      _error!,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(color: Colors.red),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _error = null;
                        _chosenAction = null; // Allows user to pick an action again
                      }),
                      child: const Text('تلاش مجدد / Try Again'),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: Stack(
                children: [
                  Container(
                    color: Colors.grey[200],
                    child: const Center(child: Icon(Icons.emergency, size: 80, color: Colors.red)),
                  ),
                  ..._buildHotspotMarkers(),
                  if (_chosenAction != null)
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: Container(
                        color: Colors.black54,
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _result?.feedback ?? 'Choosing action...',
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!_submitting && _chosenAction == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.scenario.availableActions
                      .map((action) => _ActionButton(
                        action: action,
                        sceneSafetyComplete: _sceneSafetyComplete,
                        onTap: _submitAction,
                      ))
                      .toList(),
                ),
              ),
            if (_result != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Score: ${_result!.score}  Stars: ${'★' * _result!.stars}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() {
                              _currentNode = 'start';
                              _chosenAction = null; 
                              _result = null; 
                              _tappedHotspots = [];
                              _error = null;
                            }),
                            child: const Text('Retry'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Next Scenario'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final ScenarioAction action;
  final bool sceneSafetyComplete;
  final void Function(ScenarioAction) onTap;
  
  const _ActionButton({
    required this.action,
    required this.sceneSafetyComplete,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final isSafetyAction = action.id == 'a1';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton(
        onPressed: (isSafetyAction && !sceneSafetyComplete) ? null : () => onTap(action),
        style: ElevatedButton.styleFrom(
          backgroundColor: (isSafetyAction && !sceneSafetyComplete) ? Colors.grey : null,
        ),
        child: Row(
          children: [
            Expanded(child: Text(action.text, textDirection: TextDirection.rtl)),
            if (isSafetyAction && !sceneSafetyComplete)
              const Icon(Icons.lock, size: 16, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}