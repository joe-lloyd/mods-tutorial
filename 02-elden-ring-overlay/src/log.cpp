#include "log.hpp"
#include <windows.h>
#include <fstream>
#include <mutex>
#include <string>

namespace {
    std::mutex g_log_mutex;

    std::string log_path() {
        char temp[MAX_PATH]{};
        GetTempPathA(MAX_PATH, temp);
        return std::string(temp) + "buff_tracker.log";
    }
}

void buff::log(std::string_view msg) {
    std::scoped_lock lock(g_log_mutex);
    std::ofstream f(log_path(), std::ios::app);
    if (!f.is_open()) return;

    SYSTEMTIME st;
    GetLocalTime(&st);
    char ts[32];
    wsprintfA(ts, "[%02d:%02d:%02d.%03d] ",
              st.wHour, st.wMinute, st.wSecond, st.wMilliseconds);
    f << ts;
    f.write(msg.data(), (std::streamsize)msg.size());
    f << "\n";
    OutputDebugStringA((std::string(ts) + std::string(msg) + "\n").c_str());
}

void buff::log(const std::string& msg) { log(std::string_view(msg)); }
