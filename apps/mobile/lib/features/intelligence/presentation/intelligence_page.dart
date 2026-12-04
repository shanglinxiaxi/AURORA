import 'package:flutter/material.dart';
import '../../../core/intelligence/intelligence_api_client.dart';

class IntelligencePage extends StatefulWidget {
  const IntelligencePage({super.key});

  @override
  State<IntelligencePage> createState() => _IntelligencePageState();
}

class _IntelligencePageState extends State<IntelligencePage> {
  final _controller = TextEditingController();
  final _client = IntelligenceApiClient();
  IntelligenceApiResult? _result;
  String? _error;
  bool _loading = false;
  bool _includeMemory = false;

  @override
  void dispose() {
    _controller.dispose();
    _client.close();
    super.dispose();
  }

  Future<void> _execute() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await _client.execute(
        text: _controller.text,
        includeMemoryContext: _includeMemory,
        allowNetwork: false,
        allowCloud: false,
      );
      if (mounted) setState(() => _result = result);
    } on IntelligenceApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      if (mounted) setState(() => _error = '请求失败：$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Intelligence',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text('统一请求入口。网络与云端执行默认关闭。'),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                _client.isConfigured ? Icons.link : Icons.link_off,
                color: _client.isConfigured ? Colors.green : null,
              ),
              title: Text(_client.isConfigured ? 'API 已配置' : 'API 未配置'),
              subtitle: Text(
                _client.isConfigured
                    ? '服务地址来自构建配置'
                    : '未配置 AURORA_API_BASE_URL，不会发起网络请求',
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: '输入请求',
              hintText: '例如：解释一下本地优先架构',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeMemory,
            onChanged: _loading
                ? null
                : (value) => setState(() => _includeMemory = value),
            title: const Text('允许读取本地服务端记忆上下文'),
            subtitle: const Text('关闭时不会请求记忆检索'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _loading ? null : _execute,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.bolt),
            label: Text(_loading ? '执行中…' : '提交请求'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            _ResultCard(
              title: '请求未完成',
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: 16),
            _ResultCard(
              title: '执行结果 · ${_result!.status}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_result!.text),
                  const Divider(height: 24),
                  Text('运行时：${_result!.runtime ?? '无'}'),
                  Text('网络调用：${_result!.networkUsed ? '是' : '否'}'),
                  Text('读取记忆：${_result!.memoryRead ? '是' : '否'}'),
                  Text('写入记忆：${_result!.memoryWritten ? '是' : '否'}'),
                ],
              ),
            ),
          ],
        ],
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      );
}
