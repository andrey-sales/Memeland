import 'package:material_ui/material_ui.dart';

class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    FocusScope.of(context).unfocus();
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide.none,
    );

    return Container(
      constraints: const BoxConstraints(maxWidth: 640),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          onSubmitted: widget.onSearch,
          textInputAction: TextInputAction.search,
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Buscar GIFs',
            hintStyle: const TextStyle(color: Colors.white),
            prefixIcon: const Icon(Icons.search, color: Colors.white),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _clear,
                  ),
            filled: true,
            fillColor: Colors.black26,
            contentPadding: EdgeInsets.zero,
            border: border,
          ),
        ),
      ),
    );
  }
}
