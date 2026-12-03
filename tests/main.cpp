//  mainTest.cpp (WithLand Core)
//  WithLand — Behind every survivor is a choice: the land remembers those who stayed.
//
//  Copyright (C) 2026 Alexander Sharzhukov
//
//  This program is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <https://www.gnu.org/licenses/>.

#include <withland/common/common.hpp>
#include <withland/core/colonist.hpp>
#include <withland/core/components/entityStates.hpp>

int main() {
    std::cout << "[test] start\n";
    withland::core::colonist col("Hero");
    if (col.GetName() != "Hero") {
        std::cerr << "Unexpected colonist name: " << col.GetName() << '\n';
        return 1;
    }
    std::cout << col.GetName() << std::endl;
    if (col.GetProfession() != withland::components::profession::Warrior) {
        std::cerr << "Unexpected default profession.\n";
        return 1;
    }
    if (withland::components::male_names_colonist.empty() ||
        withland::components::female_names_colonist.empty()) {
        std::cerr << "Colonist name lists must be defined and nonempty.\n";
        return 1;
    }
    std::cout << "[test] ALL OK\n";
    return 0;
}
