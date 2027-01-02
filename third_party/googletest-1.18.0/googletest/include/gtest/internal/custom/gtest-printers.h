// Copyright 2015, Google Inc.
// All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are
// met:
//
//     * Redistributions of source code must retain the above copyright
// notice, this list of conditions and the following disclaimer.
//     * Redistributions in binary form must reproduce the above
// copyright notice, this list of conditions and the following disclaimer
// in the documentation and/or other materials provided with the
// distribution.
//     * Neither the name of Google Inc. nor the names of its
// contributors may be used to endorse or promote products derived from
// this software without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
// "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
// LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
// A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
// OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
// SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
// LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
// DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
// THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
// (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
// OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// This file provides an injection point for custom printers in a local
// installation of gTest.
// It will be included from gtest-printers.h and the overrides in this file
// will be visible to everyone.
//
// Injection point for custom user configurations. See README for details
//
// ** Custom implementation starts here **

#ifndef GOOGLETEST_INCLUDE_GTEST_INTERNAL_CUSTOM_GTEST_PRINTERS_H_
#define GOOGLETEST_INCLUDE_GTEST_INTERNAL_CUSTOM_GTEST_PRINTERS_H_

// As explained (or at least as "hinted at") in the large license+comments block
// at the top of this file, if you want use your own custom printer to print
// types that YOU DO NOT OWN (precisely our case since we do not "own" Qt but
// rather merely have ideas about how we wish to print Qt things), then you must
// configure and define those printers here. More good discussion about it lives
// at:
//   https://github.com/google/googletest/issues/1149

// The following `__has_include` test is our way of conditionally "hiding" and
// "unhiding" these Qt-specific custom printers based on whether the current
// library-under-compilation actually uses Qt or not. Specifically, we need to
// build the gmock library itself, and when that is happening, Qt is not in the
// mix at all, so these Qt `#include` lines would fail. Later on, however, when
// we reach our own first-party code and first-party tests, then we want to
// "unhide" all this, which will conditionally happen because
// `__has_include(<QString>)` will resolve to true.
#if __has_include(<QString>)

#include <QByteArray>
#include <QDate>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFileInfo>
#include <QHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonValue>
#include <QMap>
#include <QPoint>
#include <QPointF>
#include <QRect>
#include <QRectF>
#include <QSize>
#include <QSizeF>
#include <QString>
#include <QTime>
#include <QUrl>
#include <QVariant>
#include <algorithm>
#include <ostream>
#include <string>
#include <utility>
#include <vector>

namespace customization_detail {

// Here we leverage Qt's own QDebug, which "knows" good pretty-printing
// strategies for many QObject types already.
template <typename T>
std::string StringifyWithQDebug(const T &value) {
  QString buffer;
  // Note: the unnamed QDebug object is destroyed after its line, and it
  // flushes content to the buffer at its time of destruction.
  QDebug(&buffer).nospace() << value;
  return buffer.toStdString();
}

}  // namespace customization_detail

inline void PrintTo(const QString &s, std::ostream *os) {
  *os << '"' << s.toStdString() << '"';
}

inline void PrintTo(const QDate &d, std::ostream *os) {
  *os << (d.isValid() ? d.toString(Qt::ISODate).toStdString()
                      : std::string("<invalid QDate>"));
}

inline void PrintTo(const QByteArray &b, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(b);
}

inline void PrintTo(const QVariant &v, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(v);
}

inline void PrintTo(const QJsonObject &o, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(o);
}
inline void PrintTo(const QJsonArray &a, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(a);
}
inline void PrintTo(const QJsonValue &v, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(v);
}
inline void PrintTo(const QJsonDocument &d, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(d);
}

inline void PrintTo(const QDateTime &dt, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(dt);
}

inline void PrintTo(const QTime &t, std::ostream *os) {
  *os << (t.isValid() ? t.toString(QStringLiteral("HH:mm:ss.zzz")).toStdString()
                      : std::string("<invalid QTime>"));
}

inline void PrintTo(const QUrl &u, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(u);
}

inline void PrintTo(const QFileInfo &fi, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(fi);
}

inline void PrintTo(const QDir &d, std::ostream *os) {
  *os << "QDir(\"" << d.path().toStdString() << "\")";
}

inline void PrintTo(const QPoint &p, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(p);
}
inline void PrintTo(const QPointF &p, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(p);
}
inline void PrintTo(const QSize &s, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(s);
}
inline void PrintTo(const QSizeF &s, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(s);
}
inline void PrintTo(const QRect &r, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(r);
}
inline void PrintTo(const QRectF &r, std::ostream *os) {
  *os << customization_detail::StringifyWithQDebug(r);
}

#endif  // __has_include(<QString>)

#endif  // GOOGLETEST_INCLUDE_GTEST_INTERNAL_CUSTOM_GTEST_PRINTERS_H_
