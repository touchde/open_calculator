import 'package:flutter_test/flutter_test.dart';
import 'package:open_calculator/core/utils/latex_renderer.dart';

void main() {
  group('LatexRenderer', () {
    test('empty input', () {
      expect(LatexRenderer.toLatex(''), '');
      expect(LatexRenderer.toLatex('   '), '');
    });

    test('basic operators', () {
      expect(LatexRenderer.toLatex('2+3'), '2 + 3');
      expect(LatexRenderer.toLatex('2-3'), '2 - 3');
      expect(LatexRenderer.toLatex('2×3'), r'2 \times 3');
      expect(LatexRenderer.toLatex('2÷3'), r'\frac{2}{3}');
    });

    test('fractions', () {
      expect(LatexRenderer.toLatex('1/2'), r'\frac{1}{2}');
      expect(LatexRenderer.toLatex('(1+2)/3'), r'\frac{\left(1 + 2\right)}{3}');
      expect(LatexRenderer.toLatex('1/2/3'), r'\frac{\frac{1}{2}}{3}');
    });

    test('powers', () {
      expect(LatexRenderer.toLatex('2^3'), r'2^{3}');
      expect(LatexRenderer.toLatex('2^3^2'), r'2^{3^{2}}');
      expect(LatexRenderer.toLatex('2^(1+1)'), r'2^{\left(1 + 1\right)}');
      expect(LatexRenderer.toLatex('-3^2'), r'-3^{2}');
    });

    test('sqrt and roots', () {
      expect(LatexRenderer.toLatex('sqrt(16)'), r'\sqrt{16}');
      expect(LatexRenderer.toLatex('sqrt(2+2)/4'), r'\frac{\sqrt{2 + 2}}{4}');
      expect(LatexRenderer.toLatex('cbrt(8)'), r'\sqrt[3]{8}');
      expect(LatexRenderer.toLatex('root(16,4)'), r'\sqrt[4]{16}');
    });

    test('functions', () {
      expect(LatexRenderer.toLatex('sin(30)'), r'\sin\left(30\right)');
      expect(LatexRenderer.toLatex('cos(60)'), r'\cos\left(60\right)');
      expect(LatexRenderer.toLatex('tan(45)'), r'\tan\left(45\right)');
      expect(LatexRenderer.toLatex('asin(0.5)'), r'\arcsin\left(0.5\right)');
      expect(LatexRenderer.toLatex('ln(e)'), r'\ln\left(e\right)');
      expect(LatexRenderer.toLatex('log(100)'), r'\log_{10}\left(100\right)');
      expect(LatexRenderer.toLatex('log2(8)'), r'\log_{2}\left(8\right)');
      expect(LatexRenderer.toLatex('abs(-5)'), r'\left|-5\right|');
      expect(LatexRenderer.toLatex('exp(2)'), 'e^{2}');
      expect(LatexRenderer.toLatex('min(1,2)'), r'\min\left(1, 2\right)');
      expect(LatexRenderer.toLatex('ncr(5,2)'), r'_{5}C_{2}');
      expect(LatexRenderer.toLatex('npr(5,2)'), r'_{5}P_{2}');
      expect(LatexRenderer.toLatex('mod(7,3)'), r'\operatorname{mod}\left(7, 3\right)');
    });

    test('constants', () {
      expect(LatexRenderer.toLatex('2π'), r'2\pi');
      expect(LatexRenderer.toLatex('π'), r'\pi');
      expect(LatexRenderer.toLatex('2e'), '2e');
    });

    test('percent and factorial', () {
      expect(LatexRenderer.toLatex('50%'), r'50\%');
      expect(LatexRenderer.toLatex('5!'), '5!');
      expect(LatexRenderer.toLatex('3!+5'), '3! + 5');
    });

    test('implicit multiplication', () {
      expect(LatexRenderer.toLatex('2(3+4)'), r'2\left(3 + 4\right)');
      expect(LatexRenderer.toLatex('(1+2)(3+4)'), r'\left(1 + 2\right)\left(3 + 4\right)');
      expect(LatexRenderer.toLatex('2π'), r'2\pi');
      expect(LatexRenderer.toLatex('3sin(30)'), r'3\sin\left(30\right)');
    });

    test('scientific numbers', () {
      expect(LatexRenderer.toLatex('2.5e3'), r'2.5 \times 10^{3}');
      expect(LatexRenderer.toLatex('1e-9'), r'1 \times 10^{-9}');
    });

    test('fallback for unparseable input', () {
      expect(LatexRenderer.toLatex('@@@'), '@@@');
      expect(LatexRenderer.toLatex('sin('), r'\sin');
    });
  });
}
