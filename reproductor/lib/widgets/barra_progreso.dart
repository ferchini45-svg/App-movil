Widget buildProgreso(double porcentaje) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LinearProgressIndicator(
        value: porcentaje / 100,
        backgroundColor: Colors.grey[300],
        color: porcentaje == 100 ? Colors.green : Colors.blue,
        minHeight: 8,
      ),
      SizedBox(height: 5),
      Text('${porcentaje.toInt()}% completado', style: TextStyle(fontSize: 12)),
    ],
  );
}