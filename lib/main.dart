import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DgmApp());
}

const _violet = Color(0xFF9B6BFF);
const _lilac = Color(0xFFD8C4FF);
const _green = Color(0xFF52D68A);
const _surface = Color(0xFF171321);
const _background = Color(0xFF0D0B13);

class DgmApp extends StatelessWidget {
  const DgmApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _violet,
      brightness: Brightness.dark,
      surface: _surface,
    );
    return MaterialApp(
      title: 'DGM 3–6–9',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: _background,
        cardTheme: const CardThemeData(
          color: _surface,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: _violet.withValues(alpha: .22),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: _violet,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
        ),
      ),
      home: const DgmHome(),
    );
  }
}

class WindowInfo {
  const WindowInfo(this.number, this.name, this.subtitle, this.icon, this.group);
  final int number;
  final String name;
  final String subtitle;
  final IconData icon;
  final String group;
}

const windows = <WindowInfo>[
  WindowInfo(1, 'Corpo', 'Saúde, energia, sono e movimento', Icons.favorite_outline, 'DOMINAR'),
  WindowInfo(2, 'Emoções', 'Consciência emocional e relacionamentos', Icons.spa_outlined, 'DOMINAR'),
  WindowInfo(3, 'Consciência', 'Identidade, valores, fé e propósito', Icons.self_improvement, 'DOMINAR'),
  WindowInfo(4, 'Intelecto', 'Pensamento crítico e aprendizagem', Icons.psychology_alt_outlined, 'GOVERNAR'),
  WindowInfo(5, 'Comunicação', 'Expressão, escuta e influência responsável', Icons.forum_outlined, 'GOVERNAR'),
  WindowInfo(6, 'Tecnologia', 'IA, automação e ferramentas digitais', Icons.memory_outlined, 'GOVERNAR'),
  WindowInfo(7, 'Produção', 'Trabalho, criação e resolução de problemas', Icons.lightbulb_outline, 'MULTIPLICAR'),
  WindowInfo(8, 'Prosperidade', 'Recursos, finanças e sustentabilidade', Icons.trending_up, 'MULTIPLICAR'),
  WindowInfo(9, 'Legado', 'Conhecimento compartilhado e contribuição', Icons.park_outlined, 'MULTIPLICAR'),
];

const journey = <String>[
  'Despertar',
  'Organizar',
  'Plantar',
  'Cultivar',
  'Corrigir',
  'Produzir',
  'Colher e multiplicar',
];

const journeyDescriptions = <String>[
  'Perceber o momento presente e abrir espaço para uma nova direção.',
  'Organizar prioridades, ambiente, tempo e recursos.',
  'Escolher uma semente e realizar a primeira ação concreta.',
  'Repetir o que funciona, cuidar do processo e aprender.',
  'Observar evidências, ajustar a rota e fortalecer o que importa.',
  'Transformar intenção em entrega com responsabilidade.',
  'Reconhecer avanços, compartilhar frutos e preparar o próximo ciclo.',
];

class DgmHome extends StatefulWidget {
  const DgmHome({super.key});

  @override
  State<DgmHome> createState() => _DgmHomeState();
}

class _DgmHomeState extends State<DgmHome> {
  int _tab = 0;
  bool _ready = false;
  int _day = 0;
  int _water = 0;
  final Set<int> _done = <int>{};
  final Map<int, int> _scores = <int, int>{};
  final TextEditingController _reflection = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restoreState();
  }

  Future<void> _restoreState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDone = prefs.getStringList('dgm_done') ?? <String>[];
      final savedScores = prefs.getString('dgm_scores');
      final decodedScores = savedScores == null
          ? <String, dynamic>{}
          : jsonDecode(savedScores) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _day = (prefs.getInt('dgm_day') ?? 0).clamp(0, 6).toInt();
        _water = (prefs.getInt('dgm_water') ?? 0).clamp(0, 10000).toInt();
        _done
          ..clear()
          ..addAll(savedDone.map(int.tryParse).whereType<int>().where((v) => v >= 0 && v < 5));
        _scores
          ..clear()
          ..addAll(decodedScores.map((key, value) => MapEntry(int.parse(key), (value as num).toInt())));
        _reflection.text = prefs.getString('dgm_reflection') ?? '';
        _ready = true;
      });
    } catch (_) {
      if (mounted) setState(() => _ready = true);
    }
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dgm_day', _day);
    await prefs.setInt('dgm_water', _water);
    await prefs.setStringList('dgm_done', _done.map((value) => value.toString()).toList());
    await prefs.setString('dgm_scores', jsonEncode(_scores));
    await prefs.setString('dgm_reflection', _reflection.text);
  }

  @override
  void dispose() {
    _reflection.dispose();
    super.dispose();
  }

  double get _progress => _done.length / 5;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _dashboard(),
      _windowsPage(),
      _routinePage(),
      _reflectionPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('DGM 3–6–9', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .4)),
        actions: [
          IconButton(
            tooltip: 'Sobre o método',
            onPressed: _about,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(child: _ready ? IndexedStack(index: _tab, children: pages) : const Center(child: CircularProgressIndicator())),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Jornada'),
          NavigationDestination(icon: Icon(Icons.window_outlined), label: 'Janelas'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Rotina'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Reflexão'),
        ],
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF38205D), Color(0xFF1B1528), Color(0xFF171321)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: _violet.withValues(alpha: .35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SUA JORNADA COMEÇA NO PRESENTE', style: TextStyle(color: _lilac, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text('Dia ${_day + 1} · ${journey[_day]}', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(journeyDescriptions[_day], style: TextStyle(color: Colors.white.withValues(alpha: .78), height: 1.45)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(value: _progress, minHeight: 8, backgroundColor: Colors.white12, color: _green),
                  )),
                  const SizedBox(width: 12),
                  Text('${(_progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              Text('${_done.length} de 5 práticas concluídas hoje', style: const TextStyle(color: _lilac, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle('Ciclo de 7 dias', 'Cada dia é um passo, não uma corrida.'),
        const SizedBox(height: 12),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final selected = index == _day;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() => _day = index);
                  _persistState();
                },
                child: Container(
                  width: 68,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: selected ? _violet.withValues(alpha: .22) : _surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? _violet : Colors.white10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('DIA ${index + 1}', style: TextStyle(fontSize: 10, color: selected ? _lilac : Colors.white60, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 5),
                      Icon(index < _day ? Icons.check_circle : Icons.circle_outlined, size: 18, color: index < _day ? _green : (selected ? _violet : Colors.white38)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle('Práticas de hoje', 'Pequenas ações com evidências reais.'),
        const SizedBox(height: 12),
        ..._practiceList(),
        const SizedBox(height: 18),
        _sectionTitle('As nove janelas', 'Três movimentos que se complementam.'),
        const SizedBox(height: 12),
        Row(
          children: [
            _groupCard('01–03', 'DOMINAR', 'Corpo · Emoções · Consciência'),
            const SizedBox(width: 8),
            _groupCard('04–06', 'GOVERNAR', 'Intelecto · Comunicação · Tecnologia'),
            const SizedBox(width: 8),
            _groupCard('07–09', 'MULTIPLICAR', 'Produção · Prosperidade · Legado'),
          ],
        ),
      ],
    );
  }

  List<Widget> _practiceList() {
    const practices = [
      ('Cuidar do corpo', 'Movimento, alimentação ou descanso consciente', Icons.directions_walk),
      ('Observar as emoções', 'Nomear o que sente sem se julgar', Icons.favorite_border),
      ('Alimentar a consciência', 'Oração, contemplação ou silêncio', Icons.auto_awesome),
      ('Aprender algo relevante', 'Leitura, estudo ou prática deliberada', Icons.menu_book_outlined),
      ('Avançar em uma prioridade', 'Uma ação concreta ligada ao seu propósito', Icons.flag_outlined),
    ];
    return List.generate(practices.length, (index) {
      final item = practices[index];
      final checked = _done.contains(index);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: CheckboxListTile(
            value: checked,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  _done.add(index);
                } else {
                  _done.remove(index);
                }
              });
              _persistState();
            },
            activeColor: _green,
            checkColor: const Color(0xFF092015),
            secondary: Icon(item.$3, color: _lilac),
            title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(item.$2, style: const TextStyle(fontSize: 12, color: Colors.white60)),
            controlAffinity: ListTileControlAffinity.trailing,
          ),
        ),
      );
    });
  }

  Widget _windowsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionTitle('Nove janelas', 'Avalie comportamentos observáveis, não seu valor como pessoa.'),
        const SizedBox(height: 8),
        const Text('Escala: 1 = ainda não comecei · 2 = reconheço, mas ajo pouco · 3 = comecei sem consistência · 4 = executo com consistência · 5 = tenho evidências de progresso e consigo manter ou compartilhar o aprendizado.', style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.5)),
        const SizedBox(height: 20),
        for (final group in ['DOMINAR', 'GOVERNAR', 'MULTIPLICAR']) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 8),
            child: Text(group, style: const TextStyle(color: _lilac, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          ),
          for (final item in windows.where((w) => w.group == group)) _windowCard(item),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _windowCard(WindowInfo item) {
    final score = _scores[item.number] ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(backgroundColor: _violet.withValues(alpha: .18), child: Icon(item.icon, color: _lilac)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${item.number.toString().padLeft(2, '0')}. ${item.name}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(item.subtitle, style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ])),
              Text(score == 0 ? '—' : '$score/5', style: const TextStyle(color: _lilac, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: List.generate(5, (i) {
                final value = i + 1;
                return ChoiceChip(
                  label: Text('$value'),
                  selected: score == value,
                  onSelected: (_) {
                    setState(() => _scores[item.number] = value);
                    _persistState();
                  },
                  selectedColor: _violet,
                  backgroundColor: _background,
                  side: BorderSide(color: score == value ? _violet : Colors.white12),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _routinePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionTitle('Rotina consciente', 'Defina horários que respeitem sua realidade.'),
        const SizedBox(height: 14),
        Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hidratação', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 5),
            const Text('Registre sua água ao longo do dia. A meta é configurável e não substitui orientação individual.', style: TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 16),
            Row(children: [
              const Icon(Icons.water_drop_outlined, color: _lilac, size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text('$_water ml registrados', style: const TextStyle(fontWeight: FontWeight.w700))),
              IconButton.filledTonal(onPressed: () {
                setState(() => _water = (_water - 250).clamp(0, 10000).toInt());
                _persistState();
              }, icon: const Icon(Icons.remove)),
              const SizedBox(width: 6),
              FilledButton.tonal(onPressed: () {
                setState(() => _water = (_water + 250).clamp(0, 10000).toInt());
                _persistState();
              }, child: const Text('+250 ml')),
            ]),
          ]),
        )),
        const SizedBox(height: 12),
        _routineTile(Icons.restaurant_outlined, 'Refeições', 'Planeje horários flexíveis, sem prescrever dieta.'),
        _routineTile(Icons.fitness_center_outlined, 'Movimento', 'Escolha uma atividade adequada ao seu dia.'),
        _routineTile(Icons.self_improvement, 'Oração e contemplação', 'Escolha uma prática e um tempo possível.', trailing: IconButton(onPressed: _openTimer, icon: const Icon(Icons.play_circle_outline, color: _lilac))),
        _routineTile(Icons.bedtime_outlined, 'Descanso', 'Proteja pausas e uma rotina de sono realista.'),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _openTimer, icon: const Icon(Icons.timer_outlined), label: const Text('Iniciar prática com temporizador')),
        const SizedBox(height: 12),
        const Text('Lembretes e notificações serão ativados após configurar permissões no Android.', style: TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _routineTile(IconData icon, String title, String subtitle, {Widget? trailing}) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: _lilac),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        trailing: trailing,
      ),
    );
  }

  Widget _reflectionPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        _sectionTitle('Fechamento do dia', 'Transforme experiência em aprendizado.'),
        const SizedBox(height: 16),
        const Text('1. Consciência', style: TextStyle(color: _lilac, fontWeight: FontWeight.w800)),
        const Text('O que aconteceu hoje? Observe sem exagerar nem minimizar.', style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 12),
        TextField(
          controller: _reflection,
          minLines: 5,
          maxLines: 9,
          onChanged: (_) => _persistState(),
          decoration: const InputDecoration(
            hintText: 'Hoje percebi que…\nUma evidência concreta foi…\nAmanhã posso ajustar…',
            filled: true,
            fillColor: _surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 18),
        _reflectionStep('2. Escolha', 'O que merece atenção ou mudança?'),
        _reflectionStep('3. Ação', 'Qual é o próximo passo pequeno e concreto?'),
        _reflectionStep('4. Evidência', 'Como saberá que realizou a ação?'),
        _reflectionStep('5. Reflexão', 'O que funcionou e o que precisa ser ajustado?'),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () async {
            await _persistState();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reflexão salva neste aparelho.')));
          },
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Concluir reflexão'),
        ),
      ],
    );
  }

  Widget _reflectionStep(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle_outline, color: _green, size: 19),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(description, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ])),
      ]),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12)),
    ]);
  }

  Widget _groupCard(String range, String label, String subtitle) {
    return Expanded(child: Container(
      height: 112,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(range, style: const TextStyle(color: _lilac, fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .4)),
        const SizedBox(height: 4),
        Expanded(child: Text(subtitle, style: const TextStyle(fontSize: 9, color: Colors.white54, height: 1.3))),
      ]),
    ));
  }

  void _openTimer() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PracticeTimerPage()));
  }

  void _about() {
    showAboutDialog(
      context: context,
      applicationName: 'DGM 3–6–9',
      applicationVersion: '1.0.0',
      applicationLegalese: 'Uma jornada de consciência, escolha, ação, evidência e reflexão. A estrutura espiritual é apresentada como fundamento de valores, sem substituir ciência ou cuidados profissionais.',
    );
  }
}

class PracticeTimerPage extends StatefulWidget {
  const PracticeTimerPage({super.key});

  @override
  State<PracticeTimerPage> createState() => _PracticeTimerPageState();
}

class _PracticeTimerPageState extends State<PracticeTimerPage> {
  Timer? _timer;
  int _selectedMinutes = 5;
  int _remaining = 300;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    if (_remaining == 0) _remaining = _selectedMinutes * 60;
    _timer?.cancel();
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
        return;
      }
      setState(() => _remaining--);
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  String get _clock {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final options = [3, 5, 10, 15, 20];
    return Scaffold(
      appBar: AppBar(title: const Text('Prática consciente')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.self_improvement, color: _lilac, size: 58),
            const SizedBox(height: 20),
            const Text('Um momento de presença', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Escolha oração, meditação, contemplação ou silêncio. Não há uma forma única ou obrigatória.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, height: 1.5)),
            const SizedBox(height: 28),
            Wrap(spacing: 8, children: options.map((m) => ChoiceChip(
              label: Text('$m min'),
              selected: _selectedMinutes == m,
              onSelected: _running ? null : (_) => setState(() {
                _selectedMinutes = m;
                _remaining = m * 60;
              }),
              selectedColor: _violet,
            )).toList()),
            const SizedBox(height: 34),
            Text(_clock, style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w300, letterSpacing: 3, color: _lilac)),
            const SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (_running)
                FilledButton.icon(onPressed: _pause, icon: const Icon(Icons.pause), label: const Text('Pausar'))
              else
                FilledButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow), label: Text(_remaining == _selectedMinutes * 60 ? 'Começar' : 'Continuar')),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  _timer?.cancel();
                  setState(() {
                    _running = false;
                    _remaining = _selectedMinutes * 60;
                  });
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reiniciar'),
              ),
            ]),
            if (_remaining == 0) ...[
              const SizedBox(height: 22),
              const Text('Prática concluída. Respire e registre como foi.', style: TextStyle(color: _green, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    );
  }
}
