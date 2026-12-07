<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $totalPemasukan = round((float) $request->user()->transaksi()->where('jenis', 'pemasukan')->sum('nominal'), 2);

        $totalPengeluaran = round((float) $request->user()->transaksi()->where('jenis', 'pengeluaran')->sum('nominal'), 2);

        $saldoTunai = round((float) $request->user()->transaksi()->where('metode', 'tunai')->where('jenis', 'pemasukan')->sum('nominal') - (float) $request->user()->transaksi()->where('metode', 'tunai')->where('jenis', 'pengeluaran')->sum('nominal'), 2);

        $saldoDigital = round((float) $request->user()->transaksi()->where('metode', 'digital')->where('jenis', 'pemasukan')->sum('nominal') - (float) $request->user()->transaksi()->where('metode', 'digital')->where('jenis', 'pengeluaran')->sum('nominal'), 2);

        $totalSaldo = round($totalPemasukan - $totalPengeluaran, 2);

        $riwayatTerbaru = $request->user()->transaksi()->orderBy('tanggal', 'desc')->orderBy('id', 'desc')->limit(5)->get();

        return response()->json([
            'totalSaldo' => $totalSaldo,
            'saldoTunai' => $saldoTunai,
            'saldoDigital' => $saldoDigital,
            'totalPemasukan' => $totalPemasukan,
            'totalPengeluaran' => $totalPengeluaran,
            'riwayatTerbaru' => $riwayatTerbaru,
        ]);
    }
}