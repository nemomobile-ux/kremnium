// SPDX-License-Identifier: LGPL-2.1-or-later
#ifndef PROXYVALIDATOR_H
#define PROXYVALIDATOR_H

#include <QPointer>
#include <QValidator>

// The validator of the Silica text fields: without strictValidation an invalid text is Intermediate, so the user can
// type it, and acceptableInput (only true for Acceptable) shows the error.
class ProxyValidator : public QValidator {
    Q_OBJECT
    Q_PROPERTY(bool strictValidation READ strictValidation WRITE setStrictValidation NOTIFY strictValidationChanged)
    Q_PROPERTY(QValidator* validator READ validator WRITE setValidator NOTIFY validatorChanged)
public:
    explicit ProxyValidator(QObject* parent = nullptr);

    bool strictValidation() const;
    void setStrictValidation(bool strict);
    QValidator* validator() const;
    void setValidator(QValidator* validator);

    QValidator::State validate(QString& input, int& pos) const override;
    void fixup(QString& input) const override;

signals:
    void strictValidationChanged();
    void validatorChanged();

private:
    bool m_strictValidation;
    QPointer<QValidator> m_validator;
};

#endif
