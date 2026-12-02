<?php

namespace App\Http\Controllers\Web\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;

class AuthController extends Controller
{
    public function showLogin(): View
    {
        return view('admin.login');
    }

    public function login(Request $request): RedirectResponse
    {
        $credentials = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $remember = $request->boolean('remember');

        if (Auth::attempt(['phone' => $credentials['phone'], 'password' => $credentials['password']], $remember)) {
            $request->session()->regenerate();

            if (! $request->user()->isAdmin()) {
                Auth::logout();
                $request->session()->invalidate();
                $request->session()->regenerateToken();

                return back()
                    ->withInput($request->only('phone'))
                    ->withErrors(['phone' => 'Akun ini tidak memiliki hak akses Administrator.']);
            }

            return redirect()->intended(route('admin.dashboard'));
        }

        return back()
            ->withInput($request->only('phone'))
            ->withErrors(['phone' => 'Nomor HP atau kata sandi administrator tidak valid.']);
    }

    public function logout(Request $request): RedirectResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('admin.login');
    }
}
