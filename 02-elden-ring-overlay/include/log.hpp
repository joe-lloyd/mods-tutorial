#pragma once
#include <string>
#include <string_view>

namespace buff {
    void log(std::string_view msg);
    void log(const std::string& msg);
}
