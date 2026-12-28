/*
This file is part of Telegram Desktop,
the official desktop application for the Telegram messaging service.

For license and copyright information please follow this link:
https://github.com/telegramdesktop/tdesktop/blob/master/LEGAL
*/
#include "larpgram/larpgram_product_names.h"

#include "lang/lang_keys.h"
#include "main/main_account.h"
#include "main/main_session.h"
#include "larpgram/larpgram_servers.h"

#include <optional>

namespace LarpGram {
namespace {

const auto kTelegramPremium = u"Telegram Premium"_q;
const auto kTelegramStars = u"Telegram Stars"_q;
const auto kTelegramStar = u"Telegram Star"_q;

struct ProductNames {
	QString premium;
	QString stars;
	QString star;
};

[[nodiscard]] std::optional<ProductNames> ProductNamesFor(
		not_null<Main::Session*> session) {
	const auto server = CurrentServerForAccount(&session->account());
	if (server.isTelegram) {
		return std::nullopt;
	}
	if (server.id == QString::fromLatin1(kOfficialServerId)) {
		return ProductNames{
			.premium = u"Larpmium"_q,
			.stars = u"LarpGram Stars"_q,
			.star = u"LarpGram Star"_q,
		};
	}
	const auto trimmed = server.name.trimmed();
	const auto name = trimmed.isEmpty() ? server.host : trimmed;
	return ProductNames{
		.premium = name + u" Premium"_q,
		.stars = name + u" Stars"_q,
		.star = name + u" Star"_q,
	};
}

void ReplaceAll(
		TextWithEntities &text,
		const QString &from,
		const QString &to) {
	const auto fromSize = int(from.size());
	const auto toSize = int(to.size());
	const auto delta = toSize - fromSize;
	auto position = int(text.text.indexOf(from));
	while (position >= 0) {
		const auto end = position + fromSize;
		text.text.replace(position, fromSize, to);
		for (auto &entity : text.entities) {
			const auto offset = entity.offset();
			const auto entityEnd = offset + entity.length();
			if (offset >= end) {
				entity = EntityInText(
					entity.type(),
					offset + delta,
					entity.length(),
					entity.data());
			} else if (entityEnd > position) {
				const auto newOffset = (offset <= position)
					? offset
					: std::min(offset, position + toSize);
				const auto newEnd = (entityEnd >= end)
					? (entityEnd + delta)
					: std::min(entityEnd, position + toSize);
				entity = EntityInText(
					entity.type(),
					newOffset,
					std::max(newEnd - newOffset, 0),
					entity.data());
			}
		}
		position = int(text.text.indexOf(from, position + toSize));
	}
}

void ReplaceNames(TextWithEntities &text, const ProductNames &names) {
	ReplaceAll(text, kTelegramPremium, names.premium);
	ReplaceAll(text, kTelegramStars, names.stars);
	ReplaceAll(text, kTelegramStar, names.star);
}

[[nodiscard]] QString ReplaceNames(QString text, const ProductNames &names) {
	return text
		.replace(kTelegramPremium, names.premium)
		.replace(kTelegramStars, names.stars)
		.replace(kTelegramStar, names.star);
}

} // namespace

QString PremiumName(not_null<Main::Session*> session) {
	const auto names = ProductNamesFor(session);
	return names ? names->premium : tr::lng_premium_summary_title(tr::now);
}

rpl::producer<QString> PremiumNameValue(not_null<Main::Session*> session) {
	const auto names = ProductNamesFor(session);
	if (!names) {
		return tr::lng_premium_summary_title();
	}
	return rpl::single(names->premium);
}

rpl::producer<QString> StarsNameValue(not_null<Main::Session*> session) {
	const auto names = ProductNamesFor(session);
	if (!names) {
		return tr::lng_credits_summary_title();
	}
	return rpl::single(names->stars);
}

QString RewriteProductNames(
		not_null<Main::Session*> session,
		QString text) {
	const auto names = ProductNamesFor(session);
	return names ? ReplaceNames(std::move(text), *names) : text;
}

TextWithEntities RewriteProductNames(
		not_null<Main::Session*> session,
		TextWithEntities text) {
	const auto names = ProductNamesFor(session);
	if (names) {
		ReplaceNames(text, *names);
	}
	return text;
}

rpl::producer<QString> RewriteProductNames(
		not_null<Main::Session*> session,
		rpl::producer<QString> text) {
	const auto names = ProductNamesFor(session);
	if (!names) {
		return text;
	}
	return std::move(text) | rpl::map([names = *names](QString value) {
		return ReplaceNames(std::move(value), names);
	});
}

rpl::producer<TextWithEntities> RewriteProductNames(
		not_null<Main::Session*> session,
		rpl::producer<TextWithEntities> text) {
	const auto names = ProductNamesFor(session);
	if (!names) {
		return text;
	}
	return std::move(text) | rpl::map([names = *names](TextWithEntities value) {
		ReplaceNames(value, names);
		return value;
	});
}

} // namespace LarpGram
