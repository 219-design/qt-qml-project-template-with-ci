//
// Copyright (c) 2020, 219 Design, LLC
// See LICENSE.txt
//
// https://www.219design.com
// Software | Electrical | Mechanical | Product Design
//
#include "gtest/gtest.h"

#include <QDateTime>
#include <QString>

namespace
{
class NavigationTest : public ::testing::Test
{
protected:
    NavigationTest() : m_name( "Fake Dialog" ), m_got_focus( false )
    {
    }

    void GetFocus()
    {
        m_got_focus = true;
    }
    void LoseFocus()
    {
        m_got_focus = false;
    }

    const QString m_name;

    bool m_got_focus;
};

TEST_F( NavigationTest, NameIsFakeDialog )
{
    EXPECT_EQ( m_name, QString( "Fake Dialog" ) );
}

TEST_F( NavigationTest, InitiallyLacksFocus )
{
    EXPECT_EQ( m_got_focus, false );
}

TEST_F( NavigationTest, GotFocus )
{
    GetFocus();
    EXPECT_EQ( m_got_focus, true );

    LoseFocus();
    EXPECT_EQ( m_got_focus, false );
}

// Demo of the Qt-aware printers. See:
//   third_party/googletest-1.18.0/googletest/include/gtest/internal/custom/gtest-printers.h
TEST_F( NavigationTest, DemoQtPrinters )
{
    const QDateTime noon( QDate( 2026, 11, 19 ), QTime( 12, 0 ) );
    const QDateTime alsoNoon = noon;
    EXPECT_EQ( noon, alsoNoon );

    // To see the printers in action, uncomment the next line.
    // The failure message will show readable QDateTime values (rather than raw bytes).
    // EXPECT_EQ( noon, noon.addSecs( 1 ) );

    // Concretely, with the custom printers, you can expect to see output containing:
    //      QDateTime(2026-11-19 12:00:00.000 PST Qt::LocalTime)
    //      QDateTime(2026-11-19 12:00:01.000 PST Qt::LocalTime)
    //
    // Instead of the old:
    //      8-byte object <4F-00 8E-AD F3-A1 01-00>
    //      8-byte object <4F-E8 91-AD F3-A1 01-00>
}

} // namespace
